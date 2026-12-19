# FizyoOyun 🎮🩺

**FizyoOyun**, serebral palsi veya ince motor gelişim geriliği yaşayan çocukların günlük el ve bilek fizik tedavi egzersizlerini oyunlaştırarak eğlenceli ve sürdürülebilir hâle getiren, **Flutter** ile geliştirilmiş çevrimdışı bir Android mobil rehabilitasyon uygulamasıdır.

## 🎯 Projenin Amacı

Evde yapılan fizik tedavi egzersizleri çocuklar için zamanla sıkıcı ve tekrarlayıcı hâle gelebilir. FizyoOyun, telefonun ön kamerasından **cihaz içi 21 noktalı el takibi (MediaPipe)** kullanarak parmak açma-kapama, bilek yönlendirme, başparmak kıskaç ve iki el koordinasyonu egzersizlerini 4 farklı oyuna dönüştürür; gelişimi haftalık grafikler ve fizyoterapist özetiyle ölçülebilir hâle getirir.

## 🕹️ Terapi Oyunları

1. **Mercan Resifi (Parmak Açma-Kapama & El-Göz Koordinasyonu):** Seçilebilir 4 deniz karakteriyle (*Nemo, Dori, Mercan, Zümrüt*) elini açıp kapatarak sağdan gelen parlayan incileri toplama.
2. **Uzay Roketi & Gezegenler (Saf Bilek Direksiyonu):** Seçilebilir 4 uzay aracıyla (*Kızıl Yıldız, Turbo Şimşek, Zümrüt UFO, Galaksi Kâşifi*) hiçbir düğmeye dokunmadan yalnızca bilek eğimiyle gezegenler arasından geçip yıldız toplama ve meteorlardan kaçma.
3. **Sihirli Balon Karnavalı (Başparmak & Kıskaç Kavrama):** Yalnızca başparmak ve işaret parmağını açıp kapatarak yükselen balonları patlatma.
4. **Gökkuşağı Sandığı (İki El / Bimanual Koordinasyon):** İki eli aynı anda açarak gökkuşağını tamamlama ve hazine sandığını açma.

## ✨ Öne Çıkan Klinik ve Erişilebilirlik Özellikleri

- **Kamerayla Kişisel El Kalibrasyonu:** Her çocuğun yumruk (kapalı) ve en açık el sınırlarını ön kamerayla ölçüp kaydeder; geçmiş ölçümleri ilerleme grafiğinde tutar ve oyun hedeflerini çocuğun sınırına uyarlar.
- **Sağ El / Sol El / İki El Gelişim Grafikleri:** Pazartesi–Pazar gerçek tarihli egzersiz süresi ve el açıklığı grafikleri; **Tümü, Sağ El, Sol El ve İki El** filtreleri ve tek dokunuşla kopyalanabilen **Fizyoterapist Raporu**.
- **Erişilebilirlik & Güvenlik:** 30 sn oyun öncesi el ısıtma, **CVI Yüksek Kontrast Modu**, **Ataksi (El Titremesi) Yumuşatma Filtresi**, **Koyu Tema (Gece Modu)** ve seans sonu yorgunluk/ağrı (RPE) bildirimi.
- **Başarıya Bağlı Seviye Sistemi:** 0 yıldız ve Seviye 1'den başlayarak hedef tekrarlar tamamlandıkça yeni dünyalar (*Mercan Resifi → Sihirli Orman → Galaksi Macerası → Gökkuşağı Adası → Şampiyonlar Zirvesi*) açılır.
- **Tamamen Çevrimdışı & Kalıcı Veri:** Tüm seanslar, kalibrasyon geçmişi ve kullanıcı tercihleri cihaz içi **SQLite** veritabanında saklanır.

## 🛠️ Kullanılan Teknolojiler

- **Framework & Dil:** Flutter / Dart
- **Platform:** Android
- **El Takibi & Kamera:** `camera`, `hand_landmarker` (on-device MediaPipe)
- **Yerel Veritabanı:** `sqflite`, `path`
- **Uygulama İkonu:** `flutter_launcher_icons`

## 📄 Proje Spesifikasyonu

Detaylı kapsam, ekran akışları, kabul ölçütleri (`K1–K5`) ve sürüm geçmişi için kök dizindeki [`SPEC.md`](SPEC.md) dosyasına bakabilirsiniz.

## 🚀 Kurulum ve Çalıştırma

```bash
git clone [https://github.com/ziynetlidya-tech/FizyoOyun.git](https://github.com/ziynetlidya-tech/FizyoOyun.git)
cd FizyoOyun
flutter pub get
flutter run
