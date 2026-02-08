import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/custom_card.dart';
import '../../models/student_model.dart';
import '../../core/constants/enums.dart';
import '../tasks/add_task_screen.dart';
import '../../models/task_model.dart';
import '../../models/problem_model.dart';
import '../payments/add_payment_dialog.dart';
import '../../providers/feature_providers.dart';
import '../students/add_student_screen.dart';
import '../../core/utils/app_utils.dart';

class StudentDetailsScreen extends ConsumerWidget {
  final StudentModel student;
  const StudentDetailsScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task),
            tooltip: 'Add Task',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddTaskScreen(student: student),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(context, ref),
            const SizedBox(height: 24),
            _buildCredentialsCard(context),
            const SizedBox(height: 24),
            _buildAttendanceGallery(context, ref),
            const SizedBox(height: 24),
            _buildStudentTasks(context, ref),
            const SizedBox(height: 24),
            _buildStudentProblems(context, ref),
            const SizedBox(height: 24),
            _buildPaymentHistory(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, WidgetRef ref) {
    return CustomCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(
              student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 32),
            ),
          ),
          const SizedBox(height: 16),
          _infoRow('الجامعة', student.university),
          _infoRow('التخصص', student.specialization),
          _infoRow('رقم الهاتف', student.phone),
          _infoRow('البريد الإلكتروني', student.email),
          _infoRow(
            'الحالة',
            student.status == StudentStatus.active
                ? 'نشط'
                : student.status == StudentStatus.suspended
                ? 'موقف'
                : student.status == StudentStatus.graduated
                ? 'خريج'
                : 'منسحب',
            color: student.status == StudentStatus.active
                ? Colors.green
                : student.status == StudentStatus.withdrawn
                ? Colors.red
                : Colors.orange,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _commIconButton(
                Icons.chat_bubble_rounded,
                'واتساب',
                Colors.green,
                () => AppUtils.shareToWhatsApp(
                  phone: student.phone,
                  message: 'مرحباً ${student.name}',
                ),
              ),
              _commIconButton(
                Icons.sms_rounded,
                'SMS',
                Colors.indigo,
                () => AppUtils.sendSMS(
                  phone: student.phone,
                  message: 'مرحباً ${student.name}',
                ),
              ),
              _commIconButton(
                Icons.call_rounded,
                'اتصال',
                Colors.blue,
                () => AppUtils.makePhoneCall(student.phone),
              ),
            ],
          ),
          const Divider(height: 32),
          _infoRow('الرصيد الحالي', '${student.balance} ر.س', isBold: true),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AddStudentScreen(student: student),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('تعديل البيانات'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade50,
                    foregroundColor: Colors.blue,
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (student.status != StudentStatus.withdrawn)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirm = await AppUtils.showConfirmDialog(
                        context,
                        'تأكيد الانسحاب',
                        'هل أنت متأكد من تحويل الطالب إلى منسحب؟\nلن يظهر الطالب للمستخدمين الآخرين.',
                      );
                      if (confirm == true) {
                        try {
                          await ref
                              .read(studentRepositoryProvider)
                              .updateStudentStatus(
                                student.id,
                                StudentStatus.withdrawn,
                              );
                          if (context.mounted) {
                            Navigator.pop(context); // Close details
                            AppUtils.showSnackBar(
                              context,
                              'تم تحويل الطالب إلى قائمة المنسحبين',
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            AppUtils.showSnackBar(
                              context,
                              'حدث خطأ: $e',
                              isError: true,
                            );
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.person_off, size: 18),
                    label: const Text('طالب منسحب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                      elevation: 0,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCredentialsCard(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'بيانات المنصة والولوج',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _infoRow('مستخدم المنصة', student.platformUsername),
          _infoRow('كلمة مرور المنصة', student.platformPassword),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceGallery(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(studentAttendanceProvider(student.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'سجل الحضور (الأدلة المصورة)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        attendanceAsync.when(
          data: (records) {
            if (records.isEmpty) {
              return const Text(
                'لم يتم العثور على سجلات حضور.',
                style: TextStyle(color: Colors.grey),
              );
            }
            return SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                      image: record.imageUrl != null
                          ? DecorationImage(
                              image: NetworkImage(record.imageUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: record.imageUrl == null
                        ? const Icon(Icons.image, color: Colors.grey)
                        : null,
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildPaymentHistory(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(studentPaymentsProvider(student.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'سجل المدفوعات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (c) => AddPaymentDialog(
                  studentId: student.id,
                  studentName: student.name,
                ),
              ),
              child: const Text('إضافة دفعة'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        paymentsAsync.when(
          data: (payments) {
            if (payments.isEmpty)
              return const Text(
                'لم يتم تسجيل مدفوعات حالياً.',
                style: TextStyle(color: Colors.grey),
              );
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final payment = payments[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.payment, color: Colors.green),
                  title: Text('${payment.amount} ر.س'),
                  subtitle: Text(
                    '${payment.paymentMethod.name.toUpperCase()} - ${payment.paymentDate.day}/${payment.paymentDate.month}',
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildStudentTasks(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(studentTasksProvider(student.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المهام الأكاديمية',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        tasksAsync.when(
          data: (tasks) {
            if (tasks.isEmpty)
              return const Text(
                'لا توجد مهام مسجلة.',
                style: TextStyle(color: Colors.grey),
              );
            return Column(
              children: tasks.map((t) => _buildTaskItem(t)).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildTaskItem(TaskModel task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'النوع: ${task.type.name} • الأولوية: ${task.priority.name}',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: task.status == TaskStatus.completed
                ? Colors.green.shade50
                : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            task.status == TaskStatus.completed ? 'مكتمل' : 'قيد العمل',
            style: TextStyle(
              fontSize: 10,
              color: task.status == TaskStatus.completed
                  ? Colors.green
                  : Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentProblems(BuildContext context, WidgetRef ref) {
    final problemsAsync = ref.watch(studentProblemsProvider(student.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'البلاغات والمشكلات',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        problemsAsync.when(
          data: (problems) {
            if (problems.isEmpty)
              return const Text(
                'لا توجد بلاغات.',
                style: TextStyle(color: Colors.grey),
              );
            return Column(
              children: problems.map((p) => _buildProblemItem(p)).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildProblemItem(ProblemModel problem) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: problem.status == ProblemStatus.open
          ? Colors.orange.shade50
          : null,
      child: ListTile(
        title: Text(
          problem.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'الحالة: ${problem.status == ProblemStatus.open ? 'مفتوح' : 'تم الحل'}',
        ),
        trailing: Icon(
          problem.status == ProblemStatus.open
              ? Icons.error_outline
              : Icons.check_circle_outline,
          color: problem.status == ProblemStatus.open
              ? Colors.orange
              : Colors.green,
        ),
      ),
    );
  }

  Widget _commIconButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
