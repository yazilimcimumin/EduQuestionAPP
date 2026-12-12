# YKS Hata Avcısı & Deneme Analiz Koçu

Çevrimdışı çalışan Flutter uygulaması; yanlış soruları yerel SQLite veritabanında saklar, tekrar tarihlerini planlar ve hata örüntülerini analiz eder.

## Yerelde çalıştırma

Flutter stable ve Android SDK kurulu olmalıdır. Depoda Android platform klasörü bulunmadığı için ilk çalıştırmadan önce bir kez oluşturun:

```bash
flutter create --platforms=android --org com.eduquestionapp .
flutter pub get
flutter run
```

Günlük Android bildirimi için oluşturulan `android/app/src/main/AndroidManifest.xml` dosyasına `<application>` satırından önce `<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />` ekleyin. Kamera/galeri görselleri cihazın uygulama dizinine kopyalanır. Veriler internet bağlantısı olmadan SQLite'ta tutulur.

## GitHub Actions ile APK

`main` dalına push veya **Actions → Build Android APK → Run workflow** ile release derlemesi başlatılır. Workflow Android dosyalarını üretir, bağımlılıkları kurar, `flutter test`, `flutter analyze` ve release APK derlemesini çalıştırır. Sonuçta Actions çalışmasının **Artifacts** bölümünden `yks-hata-avcisi-release-apk` indirilebilir.
