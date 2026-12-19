# SPEC.md – Final Projesi Spesifikasyonu

**BLP211 Mobil Programlama · Final Projesi**

| Alan | Bilgi |
| ----- | ----- |
| Ad Soyad | Ziynet Lidya AKBAL |
| Öğrenci No | 25380101051 |
| Uygulamanın adı | FizyoOyun |
| Sürüm | 1.4 |
| Tarih | 10.12.2026 |

## 1. Uygulamanın özeti

FizyoOyun, serebral palsi veya ince motor gelişim geriliği yaşayan çocukların günlük fizik tedavi egzersizlerini oyuna dönüştüren bir mobil uygulamadır. Çocuklar, ebeveynler ve fizyoterapistler tarafından ev egzersizi desteği olarak kullanılır. Tekrarlayıcı ve sıkıcı parmak açma-kapama, bilek çevirme, başparmak hareketi ve iki el koordinasyonu egzersizlerini telefonun ön kamerasıyla takip ederek eğlenceli oyunlara çevirir; gelişimi haftalık grafiklerle ölçülebilir hâle getirir.

## 2. Kapsam

### 2.1 Zorunlu özellikler

1. Kullanıcı, seçtiği deniz veya uzay karakteriyle 4 farklı terapi oyununu (parmak açma-kapama, bilek direksiyonu, başparmak kıskaç, iki el koordinasyonu) ön kamera el takibiyle veya simülatörle oynar.
2. Her oyun ekranında egzersiz süresi yalnızca kamera veya hareket başladığında sayar; kullanıcıya sıradaki hareketi anlık olarak yönlendiren geri bildirim gösterilir.
3. Ön kamerayla kişisel el kalibrasyonu (yumruk alt sınırı, en açık el üst sınırı ve geçmiş ölçüm ilerleme grafiği), sağ/sol el seçimi, koyu tema, yüksek kontrast (CVI) modu ve el titremesi yumuşatma filtresi ayarlanabilir.
4. Tamamlanan her seansın sonunda yorgunluk/ağrı durumu kaydedilir; hedef tekrar tamamlandığında kullanıcı seviye atlar; haftalık süre ve el açıklığı grafikleri Tümü, Sağ El, Sol El ve İki El olarak ayrı ayrı filtrelenebilir.
5. Tüm egzersiz geçmişi, yıldızlar, seviye ve kullanıcı tercihleri uygulama kapatılıp açıldığında cihazda kalıcı olarak saklanır.

### 2.2 Vakit kalırsa

* Fizyoterapistin haftalık özeti doğrudan PDF olarak dışa aktarabilmesi
* Sağ ve sol el için ayrı kalibrasyon profili kaydetme
* Oyun içi sesli teşvik ve alkış efektleri eklenmesi

### 2.3 Kapsam dışı

* Kullanıcı girişi, üyelik veya bulut hesabı yok.
* İnternet bağlantısı gerektiren uzak sunucu veya çevrimiçi çok oyunculu mod yok.
* Tıbbi tanı koyma veya otomatik tedavi reçetesi oluşturma yok.
* Anlık bildirim veya alarm hatırlatıcısı yok.

## 3. Ekranlar ve akış

| Ekran | Üzerinde ne var? | Buradan nereye gidilir? |
| ----- | ----- | ----- |
| Oyun Adası (Ana Ekran) | Seviye görev çubuğu, yıldız sayacı, koyu tema düğmesi, deniz ve uzay karakter seçicileri, 30 sn ısınma kartı, 4 oyun portalı ve veli/erişilebilirlik ayarları | 4 Oyun Ekranı, Kalibrasyon, Isınma, Gelişim, Rehber |
| Egzersiz Oyun Ekranları (4 Oyun) | Canlı kamera önizlemesi, kamera/simülatör geçişi, süre sayacı, skor, hareketli oyun sahnesi, canlı yönlendirme şeridi ve "Bitir" düğmesi | Seans sonu yorgunluk penceresi üzerinden Oyun Adası'na döner |
| Kişisel El Kalibrasyonu | Canlı kamera önizlemesi, kameradan yumruk ve maksimum açıklık ölçüm düğmeleri, yedek ayar çubukları, geçmiş ölçüm ilerleme grafiği ve "Kalibrasyonu Kaydet" düğmesi | Kaydedince Oyun Adası'na döner |
| 30 sn El Isıtma | 30 saniyelik geri sayım sayacı, adım adım gevşeme yönergeleri ve "Başlat / Duraklat" düğmesi | Geri okuyla veya süre bitince Oyun Adası'na döner |
| Haftalık Gelişim | Bugünün tarihi, Tümü / Sağ El / Sol El / İki El filtre çubuğu, fizyoterapist özet raporu kopyalama düğmesi, Pazartesi–Pazar egzersiz süresi, el açıklığı ve kalibrasyon grafikleri, tamamlanan seans listesi | Alt menüden Oyun Adası veya Rehber |
| Egzersiz Süre Rehberi | Çocuklar için önerilen günlük egzersiz süreleri, mola önerileri ve klinik bilgilendirme notu | Alt menüden Oyun Adası veya Gelişim |

**Akış:** Oyun Adası → Oyun Ekranı (seçilen karakter, el, kalibrasyon ve tema bilgisi gönderilir) → Yorgunluk Onayı → Oyun Adası (seans sonucu geri döner); Oyun Adası → Kalibrasyon → Oyun Adası; Oyun Adası → Gelişim / Rehber.

## 4. Kullanıcı senaryoları

1. Kullanıcı uygulamayı ilk kez açar; yıldız sayısı 0, seviye 1 olarak görünür ve ilk seviye görevi gösterilir.
2. Kullanıcı ana ekrandan bir balık veya uzay aracı seçer ve ilgili oyuna dokunur; oyun ekranı seçilen karakterle açılır ve süre 00:00 (Bekliyor) durumunda durur.
3. Kullanıcı "Kamerayla El Takibini Başlat" düğmesine dokunur; ön kamera açılır, süre saymaya başlar ve el hareketine göre ekrandaki karakter hareket ederek puan toplar.
4. Kullanıcı "Bitir" düğmesine dokunup yorgunluk durumunu seçer; seans kaydedilir, yıldız sayısı artar ve seviye hedefine ulaşıldıysa bir üst seviye açılır.
5. Kullanıcı "Kişisel El Kalibrasyonu" ekranında kamerayla kendi yumruk ve en açık el sınırlarını kaydeder; parmak açma-kapama oyunundaki hareket aralığı bu sınırlara göre otomatik uyarlanır ve ilerleme grafiğine eklenir.
6. Kullanıcı üst çubuktaki ay simgesine veya ayarlardaki koyu tema anahtarına dokunur; tüm ekranlar anında koyu temaya geçer.
7. Kullanıcı "Gelişim" sekmesini açar; bugünün günü vurgulanmış hâlde haftalık süre ve el açıklığı grafiklerini görür ve fizyoterapist özetini tek dokunuşla kopyalar.
8. Kullanıcı uygulamayı tamamen kapatıp yeniden açar; yıldızları, seviyesi, seçtiği karakterler, tema tercihi ve seans geçmişi aynen durur.

## 5. Veri

| Bilgi | Alanları |
| ----- | ----- |
| Egzersiz Seansı | egzersiz adı, çalışılan el (sağ/sol/iki el), tekrar sayısı, süre (saniye), ortalama el açıklığı, maksimum el açıklığı, yorgunluk durumu, tarih |
| Kullanıcı Durumu ve Ayarlar | mevcut seviye, seviye içi tekrar ilerlemesi, kalibrasyon alt/üst sınırları, seçilen balık, seçilen uzay aracı, aktif el, yüksek kontrast modu, titreme filtresi, koyu tema |
| Kalibrasyon Geçmişi | yumruk alt sınırı, en açık el üst sınırı, aktif hareket aralığı, ölçüm tarihi |

**Veri nerede durur?** Cihazda kalıcı; çünkü fizik tedavi gelişimi haftalar boyunca takip edilir ve uygulama kapatıldığında seans geçmişi ile kişisel kalibrasyon silinmemelidir.

## 6. Kısıtlar ve kurallar

* Flutter ile yazılacak; Android emülatör ve gerçek Android telefonda çalışacak.
* Kullanılacak ek paketler: `camera` (ön kamera görüntü akışı için), `hand_landmarker` (cihaz içi 21 noktalı el izleme için), `sqflite` ve `path` (cihazda kalıcı yerel veritabanı için), `flutter_launcher_icons` (uygulama ikonu oluşturmak için).
* Bu belgede yazmayan özellik eklenmeyecek.
* Değişken ve sınıf adlarının dili: İngilizce (Türkçe karakter kullanılmayacak).
* Kamera erişilemez olduğunda her oyun emülatör/simülatör kontrolüyle kesintisiz çalışmaya devam edecek.

## 7. Kabul ölçütleri

| No | Özellik | Adım | Beklenen sonuç |
| ----- | ----- | ----- | ----- |
| K1 | Karakter aktarımı ve oyun açılışı | Oyun Adası'nda "Dori" balığını seçip "Mercan Resifi" oyununa dokun | Oyun ekranı "Dori" karakteriyle açılır; süre "00:00 (Bekliyor)" görünür |
| K2 | Süre başlatma ve seans kaydı | Oyunda kamerayı başlat (veya ekranda sürükle), en az 2 inci topla, "Bitir"e dokunup "Çok Rahatım" seç | Oyun Adası'na dönülür; yıldız sayacı 2 artar ve seviye çubuğu ilerler |
| K3 | Seviye atlama denetimi | Seviye 1 görevi olan 5 tekrarı tamamlayıp seansı bitir | "SEVİYE ATLADIN! (Sv.2)" penceresi açılır ve rozet "Sv.2" olarak güncellenir |
| K4 | Haftalık grafik ve rapor | "Gelişim" sekmesine dokun, "Fizyoterapist İçin Haftalık Özeti Görüntüle / Kopyala" düğmesine bas | Bugünün sütununda süre ve el açıklığı çubuğu görünür; özet penceresi açılıp panoya kopyalanır |
| K5 | Koyu tema ve kalıcılık | Koyu temayı aç, uygulamayı tamamen kapat ve yeniden aç | Uygulama koyu temada açılır; önceki yıldız, seviye ve tamamlanan seanslar aynen durur |

## 8. Açık sorular ve varsayımlar

* Uygulamanın yalnızca Android cihazlarda (emülatör ve fiziksel telefon) çalıştırılacağı varsayılmıştır.
* Günlük egzersiz süre hedefinin (çocuklar için 30 dk) genel bilgilendirme amaçlı olduğu, kesin programın fizyoterapistçe belirleneceği varsayılmıştır.

## 9. Değişiklik günlüğü

| Sürüm | Tarih | Ne değişti? | Neden? |
| ----- | ----- | ----- | ----- |
| 1.0 | 06.12.2026 | İlk sürüm: 4 terapi oyunu, ön kamera el takibi, simülatör desteği, 30 sn el ısıtma, koyu tema, erişilebilirlik ayarları, haftalık grafikler ve cihaz içi kalıcı kayıt kuruldu | Serebral palsili çocuklar için çevrimdışı çalışan oyunlaştırılmış rehabilitasyon temelini oluşturmak |
| 1.1 | 07.12.2026 | Özel uygulama ikonu eklendi; seçilebilir 4 balık ve 4 uzay aracı, parlayan istiridye hedefleri, başarıya bağlı seviye atlama sistemi ve gerçek tarihli haftalık grafikler eklendi; Balon Karnavalı yalnızca başparmak-işaret parmağı kıskaç hareketine uyarlandı | Motivasyonu artırmak, gerçek tarihe göre takip sağlamak ve parmak kıskaç ölçümünü hassaslaştırmak |
| 1.2 | 08.12.2026 | Uzay Roketi oyunu düğmesiz saf bilek yönlendirmesine geçirildi; yetişkin/çocuk seçimi kaldırılıp uygulama tamamen çocuklara özel sadeleştirildi; koyu temada deniz canlısı isimlerinin okunabilirliği düzeltildi | Çocukların düğmeye dokunmadan gerçek bilek egzersizi yapması ve ekranların sadeleşmesi için |
| 1.3 | 08.12.2026 | Kişisel El Kalibrasyonu ekranına canlı ön kamera ölçümü, el antropometrisine dayalı açıklık hesabı ve geçmiş ölçüm ilerleme grafiği eklendi | Her çocuğun kendi kas açıklığına göre oyun hedeflerinin uyarlanması ve gelişimin zaman içinde izlenmesi için |
| 1.4 | 09.12.2026 | Haftalık Gelişim ekranına Tümü, Sağ El, Sol El ve İki El filtre çubuğu ile el bazlı fizyoterapist özet raporu eklendi; vakit kalırsa kapsamı güncellendi | Tek taraflı ve iki taraflı serebral palside her elin gelişimini ayrı grafikte takip edebilmek için |
