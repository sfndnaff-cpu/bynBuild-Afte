# لعبة محاكاة الدول 1.0

مشروع Flutter عربي يعمل دون اتصال. البناء يتم تلقائيًا عبر GitHub Actions.

## البناء محليًا
```bash
flutter pub get
flutter create --platforms=android --org com.example .
flutter build apk --release
```

## APK عبر GitHub Actions
ارفع الملفات إلى مستودع GitHub، ثم افتح Actions وشغّل `Build Android APK` أو نفّذ push. ستجد ملف APK في Artifacts.

الحفظ محلي على الجهاز باستخدام SharedPreferences. لا يحتاج التطبيق إلى مفتاح API أو أذونات خاصة.
