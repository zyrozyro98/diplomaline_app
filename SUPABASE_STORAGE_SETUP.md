# إعداد Supabase Storage

## الخطوات المطلوبة في Supabase Dashboard:

### 1. إنشاء Storage Bucket
1. افتح [Supabase Dashboard](https://supabase.com/dashboard)
2. اذهب إلى **Storage** من القائمة الجانبية
3. انقر على **New Bucket**
4. اسم الـ Bucket: `diplomaline`
5. اختر **Public bucket** (لأن الصور ستكون متاحة للعرض)

### 2. إعداد Storage Policies (RLS)

بعد إنشاء الـ Bucket، اذهب إلى **Policies** وأضف القواعد التالية:

#### Policy 1: السماح برفع الملفات للمستخدمين المسجلين
```sql
CREATE POLICY "Allow authenticated uploads"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'diplomaline');
```

#### Policy 2: السماح بقراءة الملفات للجميع (Public)
```sql
CREATE POLICY "Allow public read access"
ON storage.objects
FOR SELECT
TO public
USING (bucket_id = 'diplomaline');
```

#### Policy 3: السماح بحذف الملفات للمستخدمين المسجلين
```sql
CREATE POLICY "Allow authenticated delete"
ON storage.objects
FOR DELETE
TO authenticated
USING (bucket_id = 'diplomaline');
```

### 3. تنظيم المجلدات

الكود الحالي ينظم الملفات في مجلدات:
- `attendance/{studentId}/{filename}` - صور الحضور
- يمكنك إضافة مجلدات أخرى حسب الحاجة:
  - `tasks/{studentId}/{filename}` - حلول المهام
  - `receipts/{paymentId}/{filename}` - إيصالات الدفع
  - `profiles/{userId}/{filename}` - صور الملفات الشخصية

### 4. الحدود المجانية لـ Supabase Storage

✅ **الخطة المجانية تتضمن:**
- 1 GB مساحة تخزين
- 2 GB نقل بيانات شهرياً
- غير محدود من الطلبات

### 5. التحقق من الإعداد

بعد تطبيق الـ Policies، جرب رفع صورة حضور من التطبيق للتأكد من أن كل شيء يعمل بشكل صحيح.

## ملاحظات مهمة:

1. **الأمان**: الـ Bucket حالياً Public للقراءة - إذا كنت تريد حماية أكثر، يمكنك جعله Private وإضافة policies أكثر تحديداً.

2. **التكلفة**: إذا تجاوزت الحد المجاني، يمكنك الترقية أو تقليل حجم الصور قبل الرفع.

3. **النسخ الاحتياطي**: Supabase يحتفظ بنسخ احتياطية تلقائية في الخطة المدفوعة فقط.

## روابط مفيدة:
- [Supabase Storage Documentation](https://supabase.com/docs/guides/storage)
- [Storage Policies Guide](https://supabase.com/docs/guides/storage/security/access-control)
