import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/student_model.dart';
import '../../models/task_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  final StudentModel student;
  const AddTaskScreen({super.key, required this.student});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  TaskType _selectedType = TaskType.homework;
  TaskPriority _selectedPriority = TaskPriority.medium;

  bool _isLoading = false;

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (!context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_deadline),
      );
      if (time != null) {
        setState(() {
          _deadline = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final task = TaskModel(
        id: const Uuid().v4(),
        studentId: widget.student.id,
        studentName: widget.student.name,
        studentUniversity: widget.student.university,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        priority: _selectedPriority,
        status: TaskStatus.pending,
        deadline: _deadline,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(taskRepositoryProvider).createTask(task);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم إنشاء المهمة بنجاح!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ في إنشاء المهمة: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('مهمة جديدة لـ ${widget.student.name}')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<TaskType>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'نوع المهمة',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: TaskType.values
                          .where(
                            (e) =>
                                e != TaskType.editStudent &&
                                e != TaskType.deleteStudent,
                          )
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == TaskType.homework
                                    ? 'واجب منزلي'
                                    : e == TaskType.quiz
                                    ? 'كويز سريع'
                                    : 'اختبار دوري/نهائي',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'عنوان المهمة',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'الوصف التفصيلي',
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<TaskPriority>(
                      initialValue: _selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'مستوى الأولوية',
                        prefixIcon: Icon(Icons.priority_high),
                      ),
                      items: TaskPriority.values
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == TaskPriority.low
                                    ? 'منخفضة'
                                    : e == TaskPriority.medium
                                    ? 'متوسطة'
                                    : e == TaskPriority.high
                                    ? 'عالية'
                                    : 'عاجلة جداً',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPriority = v!),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('الموعد النهائي للتسليم'),
                      subtitle: Text(
                        '${_deadline.day}/${_deadline.month}/${_deadline.year} ${_deadline.hour}:${_deadline.minute}',
                      ),
                      leading: const Icon(Icons.calendar_today),
                      onTap: _selectDeadline,
                      tileColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('إضافة المهمة للطالب'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
