# YKS Hata Avcısı & Deneme Analiz Koçu

Çevrimdışı çalışan Flutter uygulaması; yanlış soruları yerel SQLite veritabanında saklar, tekrar tarihlerini planlar ve hata örüntülerini analiz eder.

## Yerelde çalıştırma

Flutter stable ve Android SDK kurulu olmalıdır. Depoda Android platform klasörü bulunmadığı için ilk çalıştırmadan önce bir kez oluşturun:

```bash
flutter create --platforms=android --org com.eduquestionapp .
flutter pub get
python3 tool/configure_android.py
flutter run
```

Kurulum betiği bildirim iznini, Android compile SDK 36 ayarını ve `flutter_local_notifications` için gerekli Java API desugaring ayarlarını ekler. Ayrıca JDK 17 ile crash veren iki `image_picker_android` lint kontrolünü devre dışı bırakır. Kamera/galeri görselleri cihazın uygulama dizinine kopyalanır. Veriler internet bağlantısı olmadan SQLite'ta tutulur.

## GitHub Actions ile APK

`main` dalına push veya **Actions → Build Android APK → Run workflow** ile release derlemesi başlatılır. Workflow Android dosyalarını üretir, bağımlılıkları kurar, `flutter test`, `flutter analyze` ve release APK derlemesini çalıştırır. Sonuçta Actions çalışmasının **Artifacts** bölümünden `yks-hata-avcisi-release-apk` indirilebilir.
