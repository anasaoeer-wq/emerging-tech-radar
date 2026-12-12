# مرصد التقنية | Emerging Tech Radar

تطبيق عربي لرصد التقنيات الناشئة وتنظيمها وتصنيفها ومتابعتها.

## الحالة الحالية
- تطبيق Flutter/Dart مهيأ لـ Android وWeb.
- واجهة عربية RTL بتصميم Material 3.
- بيانات تجريبية محلية داخل التطبيق، دون RSS أو APIs أو خدمات بيانات خارجية.
- البحث والتصفية والعرض التفصيلي والحفظ محلياً أثناء تشغيل التطبيق.
- GitHub Actions للتحقق من المشروع وبناء نسخة Web ونشرها على GitHub Pages.

## تشغيل التطبيق
يتطلب Flutter SDK:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## بناء Android
```bash
flutter build apk --release
```

الناتج: `build/app/outputs/flutter-apk/app-release.apk`

## المعاينة المباشرة
بعد نجاح سير عمل Pages وتفعيله، ستكون المعاينة:
https://anasaoeer-wq.github.io/emerging-tech-radar/

## ملاحظة حول البيانات
المحتوى الحالي بيانات توضيحية محلية لا تمثل رصداً حياً أو تحديثات آنية. لا يتصل التطبيق بأي مزود بيانات خارجي.
