import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/utils/app_utils.dart';
import '../../providers/feature_providers.dart';
import '../../core/constants/enums.dart';
import '../../providers/auth_controller.dart';

class SubmissionDialog extends ConsumerStatefulWidget {
  final String taskId;
  final String title;
  const SubmissionDialog({
    super.key,
    required this.taskId,
    required this.title,
  });

  @override
  ConsumerState<SubmissionDialog> createState() => _SubmissionDialogState();
}

class _SubmissionDialogState extends ConsumerState<SubmissionDialog> {
  bool _isLoading = false;
  File? _image;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await ref
            .read(taskRepositoryProvider)
            .uploadTaskFile(_image!, widget.taskId);
      }

      final currentUser = ref.read(authControllerProvider).value;
      await ref
          .read(taskRepositoryProvider)
          .updateTaskStatus(
            widget.taskId,
            TaskStatus.completed,
            solutionFiles: imageUrl != null ? [imageUrl] : [],
            assignedTo: currentUser?.id,
          );

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم تسليم الحل بنجاح!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'خطأ في تسليم الحل: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('تسليم الحل لـ ${widget.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_image != null)
            Container(
              height: 150,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: FileImage(_image!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const Text('أرفق إثبات إكمال الحل:'),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.attach_file),
            label: const Text('اختر صورة الحل'),
          ),
        ],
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
              : const Text('تسليم الحل'),
        ),
      ],
    );
  }
}
