import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/staff_request_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';

class SubmitRequestDialog extends ConsumerStatefulWidget {
  const SubmitRequestDialog({super.key});

  @override
  ConsumerState<SubmitRequestDialog> createState() =>
      _SubmitRequestDialogState();
}

class _SubmitRequestDialogState extends ConsumerState<SubmitRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _detailsController = TextEditingController();
  RequestType _selectedType = RequestType.leave;
  bool _isLoading = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final currentUser = ref.read(authControllerProvider).value;
      if (currentUser == null) return;

      final request = StaffRequestModel(
        id: const Uuid().v4(),
        requesterId: currentUser.id,
        requesterName: currentUser.name,
        requesterRole: currentUser.role,
        type: _selectedType,
        details: _detailsController.text.trim(),
        status: RequestStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(requestRepositoryProvider).createRequest(request);

      // Log action
      await ref
          .read(logRepositoryProvider)
          .recordLog(
            actorId: currentUser.id,
            actorName: currentUser.name,
            action: 'Submit Request',
            details: 'Request Type: ${_selectedType.name}',
          );

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم إرسال الطلب بنجاح');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'خطأ في إرسال الطلب: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('رفع طلب للإدارة'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<RequestType>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'نوع الطلب'),
                items: RequestType.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(_getRequestTypeArabic(e)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _detailsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'تفاصيل الطلب',
                  hintText: 'اشرح طلبك بالتفصيل...',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
              ),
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
              : const Text('إرسال'),
        ),
      ],
    );
  }

  String _getRequestTypeArabic(RequestType type) {
    switch (type) {
      case RequestType.leave:
        return 'إجازة';
      case RequestType.advancePayment:
        return 'سلفة مالية';
      case RequestType.salaryIssue:
        return 'استفسار راتب';
      case RequestType.technicalSupport:
        return 'دعم فني';
      case RequestType.supplies:
        return 'طلب مستلزمات';
      case RequestType.other:
        return 'أخرى';
    }
  }
}
