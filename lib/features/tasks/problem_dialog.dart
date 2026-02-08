import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../../models/problem_model.dart';
import '../../models/student_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProblemDialog extends ConsumerStatefulWidget {
  final String studentId;
  final ProblemType initialType;
  const ProblemDialog({
    super.key,
    required this.studentId,
    required this.initialType,
  });

  @override
  ConsumerState<ProblemDialog> createState() => _ProblemDialogState();
}

class _ProblemDialogState extends ConsumerState<ProblemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  late ProblemType _selectedType;
  ProblemPriority _selectedPriority = ProblemPriority.medium;
  bool _isLoading = false;
  String? _attachmentBase64;
  File? _selectedImage;

  StudentModel? _selectedStudent;

  String? _currentSubtype;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  void _updateDescription() {
    final sb = StringBuffer();

    // Add Subtype if exists
    if (_currentSubtype != null) {
      sb.writeln(_currentSubtype);
      sb.writeln();
    }

    if (_selectedStudent != null) {
      final isTaskProblem =
          _selectedType == ProblemType.homework ||
          _selectedType == ProblemType.quiz ||
          _selectedType == ProblemType.exam ||
          _selectedType == ProblemType.missingGrade;

      final isAttendanceProblem =
          _selectedType == ProblemType.attendance ||
          _selectedType == ProblemType.lowAttendance ||
          _selectedType == ProblemType.noAttendanceToday;

      // Add Student Details based on Type
      sb.writeln('اسم الطالب: ${_selectedStudent!.name}');

      sb.writeln('الجامعة: ${_selectedStudent!.university}');
      sb.writeln('التخصص: ${_selectedStudent!.specialization}');

      if (!isAttendanceProblem && !isTaskProblem) {
        sb.writeln('رقم الهاتف: ${_selectedStudent!.phone}');
      }

      if (_selectedType == ProblemType.dataCorrection) {
        sb.writeln('⚠️ طلب تصحيح بيانات:');
        sb.writeln('البيان المراد تصحيحه: ...');
        sb.writeln('القيمة الصحيحة: ...');
      } else if (_selectedType == ProblemType.withdrawnStudent) {
        sb.writeln('🚫 إشعار انسحاب طالب:');
        sb.writeln('سبب الانسحاب (إن وجد): ...');
        sb.writeln(
          'تاريخ طلب الانسحاب: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
        );
      } else if (isAttendanceProblem) {
        sb.writeln('📅 تقرير حضور وغياب:');
        if (_selectedType == ProblemType.lowAttendance) {
          sb.writeln('ملاحظة: نسبة حضور الطالب منخفضة وتحتاج مراجعة.');
        }
        if (_selectedType == ProblemType.noAttendanceToday) {
          sb.writeln('تنبيه: الطالب لم يسجل حضور لهذا اليوم.');
        }
        sb.writeln(
          'التاريخ المستهدف: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
        );
      } else if (isTaskProblem) {
        final taskName = _selectedType == ProblemType.homework
            ? 'الواجب'
            : (_selectedType == ProblemType.quiz
                  ? 'الكويز'
                  : (_selectedType == ProblemType.exam
                        ? 'الاختبار'
                        : 'الدرجة'));
        sb.writeln('📝 تقرير إنجاز المهام ($taskName):');
        if (_selectedType == ProblemType.missingGrade) {
          sb.writeln('المشكلة: الطالب يشتكي من نقص في الدرجة.');
        } else {
          sb.writeln('المشكلة: الطالب لم يقم بحل $taskName الموكل إليه.');
        }
      } else if (_selectedType == ProblemType.payment) {
        sb.writeln('💰 بلاغ مالي:');
        sb.writeln('نوع الإشكال المادي: ...');
      }

      if (_selectedType == ProblemType.dataCorrection ||
          _selectedType == ProblemType.incorrectCredentials ||
          isTaskProblem) {
        sb.writeln('--- بيانات دخول المنصة ---');
        sb.writeln('اسم المستخدم: ${_selectedStudent!.platformUsername}');
        sb.writeln('كلمة المرور: ${_selectedStudent!.platformPassword}');
      }

      sb.writeln('---');
    }

    _descController.text = sb.toString().trim();
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final targetStudentId = widget.studentId == 'general'
        ? _selectedStudent?.id
        : widget.studentId;

    if (targetStudentId == null) {
      AppUtils.showSnackBar(context, 'يرجى اختيار الطالب', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final currentUser = ref.read(authControllerProvider).value;
      final problem = ProblemModel(
        id: const Uuid().v4(),
        studentId: targetStudentId,
        reportedBy: currentUser?.id ?? 'System',
        type: _selectedType,
        description: _descController.text.trim(),
        status: ProblemStatus.open,
        priority: _selectedPriority,
        attachmentBase64: _attachmentBase64,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(problemRepositoryProvider).reportProblem(problem);

      // 1. Determine which roles should be notified
      List<UserRole> targetRoles = [UserRole.admin]; // Admin always notified

      switch (_selectedType) {
        case ProblemType.attendance:
        case ProblemType.lowAttendance:
        case ProblemType.noAttendanceToday:
          targetRoles.add(UserRole.communication);
          break;
        case ProblemType.quiz:
        case ProblemType.homework:
          targetRoles.add(UserRole.homework);
          targetRoles.add(UserRole.communication);
          break;
        case ProblemType.exam:
        case ProblemType.missingGrade:
          targetRoles.add(UserRole.exam);
          targetRoles.add(UserRole.communication);
          break;
        case ProblemType.platform:
          targetRoles.add(UserRole.communication);
          break;
        case ProblemType.payment:
          targetRoles.add(UserRole.accountant);
          targetRoles.add(UserRole.communication);
          break;
        case ProblemType.dataCorrection:
        case ProblemType.withdrawnStudent:
          targetRoles.add(UserRole.dataManagement);
          break;
        case ProblemType.incorrectCredentials:
          targetRoles.add(UserRole.communication);
          break;
      }

      // 2. Send Notifications
      await ref
          .read(notificationRepositoryProvider)
          .notifyStaffByRoles(
            roles: targetRoles,
            title: 'بلاغ جديد: ${_selectedType.arabicName}',
            body: 'أبلغ ${currentUser?.name} عن مشكلة جديدة لصالح طالب.',
            type: NotificationType.problem,
            data: {'problemId': problem.id, 'type': _selectedType.name},
          );

      // Record System Log
      if (currentUser != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: currentUser.id,
              actorName: currentUser.name,
              action: 'Reported Issue',
              details: 'Issue: ${_selectedType.name} - ${problem.id}',
            );
      }

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم إرسال البلاغ بنجاح!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'خطأ في إرسال البلاغ: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only fetch students if this is a general ticket (not assigned to specific ID yet)
    final studentsAsync = widget.studentId == 'general'
        ? ref.watch(studentsListProvider(''))
        : const AsyncValue<List<StudentModel>>.data([]);

    // Watch specific student if ID is provided
    if (widget.studentId != 'general') {
      final specificStudent = ref.watch(studentByIdProvider(widget.studentId));
      specificStudent.whenData((student) {
        if (student != null && _selectedStudent != student) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedStudent = student;
                _updateDescription();
              });
            }
          });
        }
      });
    }

    final user = ref.watch(authControllerProvider).value;
    final perms = ref.watch(problemPermissionsProvider).value ?? {};
    final rolePerms = perms[user?.role.name] ?? [];

    List<ProblemType> allowedTypes = user?.role == UserRole.admin
        ? ProblemType.values
        : ProblemType.values.where((t) {
            if (user?.role == UserRole.communication) {
              // Default allowed types for communication if perms empty
              if (rolePerms.isEmpty) {
                return [
                  ProblemType.attendance,
                  ProblemType.homework,
                  ProblemType.quiz,
                  ProblemType.exam,
                  ProblemType.payment,
                  ProblemType.dataCorrection,
                  ProblemType.withdrawnStudent,
                  ProblemType.missingGrade,
                  ProblemType.lowAttendance,
                  ProblemType.noAttendanceToday,
                ].contains(t);
              }
            }
            if (t == widget.initialType) return true;
            return rolePerms.contains(t.name);
          }).toList();

    // Safety check: ensure _selectedType is in the allowed list
    if (allowedTypes.isNotEmpty && !allowedTypes.contains(_selectedType)) {
      _selectedType = allowedTypes.first;
      _currentSubtype = null;
      // Schedule description update since type changed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _updateDescription();
        }
      });
    }

    return AlertDialog(
      title: const Text('إرسال بلاغ عن مشكلة'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Student Selection (Only if general)
              if (widget.studentId == 'general') ...[
                studentsAsync.when(
                  data: (students) {
                    return Autocomplete<StudentModel>(
                      optionsBuilder: (textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<StudentModel>.empty();
                        }
                        return students.where((student) {
                          return student.name.contains(textEditingValue.text) ||
                              student.phone.contains(textEditingValue.text);
                        });
                      },
                      displayStringForOption: (option) => option.name,
                      onSelected: (selection) {
                        setState(() {
                          _selectedStudent = selection;
                          _updateDescription();
                        });
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onEditingComplete) {
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              onEditingComplete: onEditingComplete,
                              decoration: InputDecoration(
                                labelText: 'اسم الطالب (اختياري)',
                                hintText: 'ابحث عن الطالب...',
                                prefixIcon: const Icon(Icons.person_search),
                                border: const OutlineInputBorder(),
                                suffixIcon: _selectedStudent != null
                                    ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      )
                                    : null,
                              ),
                            );
                          },
                      optionsViewBuilder: (context, onSelected, options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 4,
                            child: SizedBox(
                              width: 300,
                              height: 200,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: options.length,
                                itemBuilder: (context, index) {
                                  final option = options.elementAt(index);
                                  return ListTile(
                                    title: Text(option.name),
                                    subtitle: Text(option.university),
                                    onTap: () => onSelected(option),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),
              ],

              DropdownButtonFormField<ProblemType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'نوع المشكلة'),
                items: allowedTypes
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.arabicName)),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedType = v!;
                    _currentSubtype = null; // Reset subtype
                    _descController.clear();
                    _updateDescription();
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildSubtypeDropdown(user?.role),
              if (_selectedType == ProblemType.dataCorrection ||
                  _selectedType == ProblemType.homework ||
                  _selectedType == ProblemType.quiz ||
                  _selectedType == ProblemType.attendance ||
                  _selectedType == ProblemType.exam ||
                  _selectedType == ProblemType.missingGrade)
                const SizedBox(height: 16),
              DropdownButtonFormField<ProblemPriority>(
                initialValue: _selectedPriority,
                decoration: const InputDecoration(labelText: 'الأولوية'),
                items: ProblemPriority.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(_getPriorityArabicName(e)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedPriority = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'شرح المشكلة بالتفصيل (أو اختر من القائمة)',
                  hintText: 'تفاصيل إضافية...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              _buildAttachmentSection(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const CircularProgressIndicator()
              : const Text('إرسال البلاغ'),
        ),
      ],
    );
  }

  Widget _buildSubtypeDropdown(UserRole? role) {
    List<String> subtypes = [];
    String label = 'تفاصيل المشكلة';

    switch (_selectedType) {
      case ProblemType.dataCorrection:
        subtypes = ['تصحيح البيانات', 'منسحب', 'بيانات خطأ'];
        label = 'نوع مشكلة البيانات';
        break;
      case ProblemType.homework: // Fallthrough
      case ProblemType.quiz:
        subtypes = ['لم يتم الحل نهائياً', 'لم يتم الحل كاملاً', 'درجة ناقصة'];
        label = 'تفاصيل المهمة';
        break;
      case ProblemType.attendance:
      case ProblemType.lowAttendance:
      case ProblemType.noAttendanceToday:
        subtypes = [
          'التوثيق غير واضح',
          'نسبة الحضور ناقصة',
          'ماعندهم حضور اليوم',
          'لم يتم التحضير',
        ];
        label = 'تفاصيل الحضور';
        break;
      case ProblemType.payment:
        subtypes = ['لم يدفع', 'دفع جزئي', 'مشكلة في الإيصال'];
        label = 'التفاصيل المالية';
        break;
      case ProblemType.exam: // Fallthrough
      case ProblemType.missingGrade:
        subtypes = ['درجة ناقصة', 'لم يتم حل الاختبار', 'التوثيق غير واضح'];
        label = _selectedType == ProblemType.exam
            ? 'تفاصيل الاختبار'
            : 'تفاصيل الدرجة';
        break;
      default:
        return const SizedBox.shrink();
    }

    return DropdownButtonFormField<String>(
      initialValue: _currentSubtype,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: subtypes
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {
        if (v != null) {
          setState(() {
            _currentSubtype = v;
            _updateDescription();
          });
        }
      },
    );
  }

  Widget _buildAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إرفاق صورة إثبات (اختياري)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
        ),
        SizedBox(height: 12.h),
        if (_selectedImage != null)
          Stack(
            children: [
              Container(
                height: 150.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  image: DecorationImage(
                    image: FileImage(_selectedImage!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () => setState(() {
                    _selectedImage = null;
                    _attachmentBase64 = null;
                  }),
                ),
              ),
            ],
          )
        else
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('التقاط/اختيار صورة'),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 50.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );
    if (image != null) {
      final base64 = await AppUtils.fileToBase64(File(image.path));
      setState(() {
        _selectedImage = File(image.path);
        _attachmentBase64 = base64;
      });
    }
  }

  String _getPriorityArabicName(ProblemPriority priority) {
    switch (priority) {
      case ProblemPriority.low:
        return 'منخفضة';
      case ProblemPriority.medium:
        return 'متوسطة';
      case ProblemPriority.high:
        return 'عالية جداً';
    }
  }
}
