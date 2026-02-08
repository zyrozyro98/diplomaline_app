import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../models/payment_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';

class AddPaymentDialog extends ConsumerStatefulWidget {
  final String studentId;
  final String studentName;
  const AddPaymentDialog({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  ConsumerState<AddPaymentDialog> createState() => _AddPaymentDialogState();
}

class _AddPaymentDialogState extends ConsumerState<AddPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  PaymentMethod _selectedMethod = PaymentMethod.alRajhi;
  bool _isLoading = false;
  File? _receiptImage;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (image != null) {
        setState(() => _receiptImage = File(image.path));
      }
    } catch (e) {
      AppUtils.showSnackBar(
        context,
        'حدث خطأ في الاتصال بالكاميرا',
        isError: true,
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      String? receiptUrl;
      if (_receiptImage != null) {
        receiptUrl = await ref
            .read(paymentRepositoryProvider)
            .uploadReceipt(_receiptImage!);
      }

      final currentUser = ref.read(authControllerProvider).value;
      final payment = PaymentModel(
        id: const Uuid().v4(),
        studentId: widget.studentId,
        studentName: widget.studentName,
        amount: double.parse(_amountController.text),
        paymentDate: DateTime.now(),
        paymentMethod: _selectedMethod,
        notes: _notesController.text.trim(),
        receiptUrl: receiptUrl,
        verifiedBy: currentUser?.id, // Auto-verified if added by staff
        createdAt: DateTime.now(),
      );

      await ref.read(paymentRepositoryProvider).recordPayment(payment);
      if (mounted) {
        Navigator.pop(context);
        AppUtils.showSnackBar(context, 'تم تسجيل الدفعة بنجاح!');
      }
    } catch (e) {
      AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_card_rounded,
                        color: Colors.blue,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'تسجيل دفعة طالب',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  widget.studentName,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 24.h),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'المبلغ المستلم (ر.س)',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'يرجى إدخال المبلغ' : null,
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<PaymentMethod>(
                  value: _selectedMethod,
                  decoration: InputDecoration(
                    labelText: 'طريقة التحويل',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: PaymentMethod.values
                      .map(
                        (m) => DropdownMenuItem(value: m, child: Text(m.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedMethod = v!),
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'ملاحظات العملية',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                _buildImagePicker(),
                SizedBox(height: 32.h),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'اعتماد وتسجيل العملية',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'إلغاء التعديلات',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return InkWell(
      onTap: _pickImage,
      child: Container(
        height: 120.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.grey.shade200,
            style: BorderStyle.values[0],
          ), // simplified
        ),
        child: _receiptImage == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.attachment_rounded, color: Colors.grey),
                  Text(
                    'إرفاق صورة الإيصال',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.file(_receiptImage!, fit: BoxFit.cover),
              ),
      ),
    );
  }
}
