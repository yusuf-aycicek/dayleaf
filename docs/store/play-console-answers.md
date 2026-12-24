# Play Console cevapları

Play Console'daki "Uygulama içeriği" (App content) formları ve mağaza girişi için
hazır cevaplar. Her cevabın yanında gerekçesi var; form değişirse gerekçeye bakarak
karar verebilirsin. Dayanak: `android/app/src/main/AndroidManifest.xml` (yalnızca
`SET_WALLPAPER` izni; `INTERNET` izni manifestten kaldırılmış, yedekleme kapalı) ve
[gizlilik politikası](../privacy-policy.md).

## 1. Gizlilik politikası

**Adres:** https://yusuf-aycicek.github.io/dayleaf/privacy-policy

Formu göndermeden önce adresi tarayıcıda aç ve sayfanın açıldığını gör (GitHub
Pages'in açık olması gerekir). Uygulamadaki Hakkında ekranı da aynı adrese gider.

## 2. Uygulama erişimi (App access)

**Cevap:** "Tüm işlevler özel erişim gerektirmeden kullanılabilir" (All functionality
is available without special access).

Gerekçe: hesap, giriş, şifre, abonelik ya da bölgeye göre kısıtlanan bir bölüm yok.

## 3. Reklamlar (Ads)

**Cevap:** Hayır, uygulamada reklam yok.

Gerekçe: reklam SDK'sı yok; uygulamanın internet izni bile yok.

## 4. İçerik derecelendirmesi (Content rating, IARC anketi)

- **E-posta:** IARC sertifikasının gideceği kendi e-posta adresin.
- **Kategori:** "Diğer tüm uygulama türleri" (All other app types). Uygulama oyun değil;
  "Referans, haber ya da eğitim" de seçilebilir, cevaplar aynı kalır.

| Soru | Cevap | Gerekçe |
|---|---|---|
| Şiddet (violence) | Hayır | İçerikte şiddet yok |
| Korku (fear) | Hayır | |
| Cinsellik, çıplaklık | Hayır | |
| Küfür ya da kaba dil | Hayır | İçerik dosyaları elle yazıldı ve doğrulandı |
| Uyuşturucu, alkol, tütün | Hayır | |
| Kumar ya da benzetimi | Hayır | |
| Kullanıcılar birbiriyle iletişim kurabiliyor mu / içerik paylaşabiliyor mu | Hayır | Sohbet ya da kullanıcı içeriği yok. "Paylaş" yalnızca bir görseli Android paylaşım menüsüne verir; uygulama kullanıcılar arasında aracılık etmez |
| Kullanıcının konumunu paylaşıyor mu | Hayır | Konum izni yok |
| Dijital ürün satın alma | Hayır | Uygulama içi satın alma yok |
| İnternete sınırsız erişim (web tarayıcısı vb.) | Hayır | İnternet izni yok |

**Beklenen sonuç:** PEGI 3, ESRB Everyone, USK 0 ve benzerleri ("herkes için").

## 5. Hedef kitle ve içerik (Target audience and content)

**Önerilen yaş grupları:** 13–15, 16–17 ve 18+ (yani **13 yaş ve üstü**). 13 yaş
altını seçme.

Gerekçe:

- İçerik herkese uygun, ama uygulama çocuklara yönelik değil: yazılım ipuçları, Git ve
  Linux komutları, felsefe ve psikoloji kavramları yetişkin ve gençlere hitap ediyor.
- 13 yaş altı bir grup seçilirse uygulama Google'ın **Aileler politikasına** (Families
  Policy) girer. Bu ek bir inceleme, ek beyanlar ve "çocuklara yönelik" içerik
  kuralları getirir; bu uygulamanın amacına göre gereksiz bir yük.
- 18+ seçmek de gerekmiyor: içerikte yetişkinlere özel bir şey yok, gençler için
  (İngilizce kelime, genel kültür) faydalı. 18+ yalnızca kitleyi boşuna daraltır.

Ek sorular:

- **Uygulama çocukların ilgisini çekebilir mi?** Hayır. Gerekçe: çizgi film, oyun,
  çocuk karakteri yok; mağaza görselleri sade ve yetişkin tasarımında.
- **Mağaza girişi çocuklara yönelik mi?** Hayır.

## 6. Veri güvenliği (Data safety)

**Uygulama, gerekli kullanıcı veri türlerinden herhangi birini topluyor ya da
paylaşıyor mu?** **Hayır.**

Bu "Hayır" cevabıyla formun geri kalanı (veri türleri, amaçlar) atlanır. Varsa şu
sorular:

- **Toplanan veriler aktarım sırasında şifreleniyor mu?** Uygulanmaz; hiçbir veri
  aktarılmıyor.
- **Kullanıcılar verilerinin silinmesini isteyebilir mi?** Uygulanmaz; toplanan veri
  yok. (Telefondaki veriler uygulamanın verisini temizlemek ya da uygulamayı kaldırmakla
  silinir.)

Gerekçe (Google'ın tanımına göre):

- Google'ın Veri güvenliği formunda "toplama", verinin **cihazdan dışarı aktarılması**
  demektir. Dayleaf'in internet izni yok, dolayısıyla hiçbir veriyi cihazdan
  gönderemez.
- Ayarlar, geçmiş ve favoriler yalnızca telefonda, uygulamanın kendi depolama alanında
  tutulur. Google'a göre cihazda kalan veri toplanmış sayılmaz.
- Yedekleme yok (1.1.2'den itibaren): `allowBackup="false"` ve
  `res/xml/data_extraction_rules.xml`, verileri Android'in bulut yedeğinden de cihazdan
  cihaza aktarımdan da çıkarır. `test/data/no_backup_test.dart` bunu denetler.
- Analitik, çökme raporu, reklam ya da üçüncü taraf SDK'sı yok.
- "Paylaş" düğmesi kullanıcının kendi başlattığı bir işlem: görsel Android paylaşım
  menüsüne verilir, kullanıcı nereye gideceğini seçer. Google bunu da toplama ya da
  paylaşım saymaz.

## 7. Diğer beyanlar

| Form | Cevap |
|---|---|
| Uygulama içi satın alma | Yok |
| Abonelik | Yok |
| Haber uygulaması mı? | Hayır |
| COVID-19 takip / durum uygulaması mı? | Hayır |
| Devlet uygulaması mı? | Hayır |
| Finans özellikleri | Yok |
| Sağlık özellikleri | Yok |
| Hesap oluşturma / hesap silme | Hesap yok, dolayısıyla silme bağlantısı gerekmez |
| Ön plan hizmeti (foreground service) izinleri | Kullanılmıyor (günlük değişim WorkManager ile) |
| Tam ekran bildirim, konum, fotoğraf/video izinleri | Kullanılmıyor |

## 8. Kategori ve etiketler

- **Uygulama mı, oyun mu:** Uygulama.
- **Kategori önerisi: Kişiselleştirme (Personalization).** Uygulamanın yaptığı iş duvar
  kağıdını değiştirmek; kullanıcılar onu duvar kağıdı uygulamalarının arasında arar.
  "Eğitim" de savunulabilir (kelime öğretiyor), ama Eğitim kategorisinde dil öğrenme
  uygulamalarıyla yarışır ve öğretmen onaylı / aileler beklentileriyle
  karşılaştırılır. İlk yayın için Kişiselleştirme daha doğru; daha sonra
  değiştirilebilir.
- **Etiketler (Play Console en fazla 5 etiket seçtirir, listeden seçilir):**
  Duvar kağıtları (Wallpapers), Kişiselleştirme, Dil öğrenme (Language learning),
  Kelime dağarcığı (Vocabulary), Eğitici (Educational). Listede tam karşılığı yoksa en
  yakını seç.
- **İletişim bilgileri:** Play Console'un istediği geliştirici e-postası (zorunlu).
  Web sitesi olarak depo adresi verilebilir: https://github.com/yusuf-aycicek/dayleaf

## 9. Mağaza girişi metinleri

Güncel metinler [`docs/store-listing.md`](../store-listing.md) dosyasında; Play'in
uzunluk sınırları (`test/data/store_listing_test.dart`) testle denetleniyor. Buraya
kopyaladım ki tek yerden doldurabilesin; değişiklik olursa önce `store-listing.md`
güncellenir.

### Türkçe (tr-TR)

**Uygulama adı:** Dayleaf: Günlük Duvar Kağıdı

**Kısa açıklama:**

Her gün yeni duvar kağıdı: kelime, ipucu, bilgi; 50 stil. Çevrimdışı, reklamsız.

**Uzun açıklama:** `docs/store-listing.md` içindeki `long:tr` bloğu (20 ilgi alanı,
10 ailede 50 stil, aralıklı tekrar, çevrimdışı ve gizlilik).

### English (en-US)

**App name:** Dayleaf: Daily Wallpaper

**Short description:**

A new wallpaper every day: words, tips, facts in 50 styles. Offline, no ads.

**Full description:** the `long:en` block in `docs/store-listing.md`.

## 10. Grafikler

| Alan | Dosya |
|---|---|
| Uygulama simgesi (512x512) | `docs/store/icon-512.png` |
| Öne çıkan görsel (1024x500) | `docs/store/feature-graphic-tr.png`, `docs/store/feature-graphic-en.png` |
| Telefon ekran görüntüleri (1080x1920, 9:16, 6 tane) | `docs/store/screenshots/tr/`, `docs/store/screenshots/en/` |

Görseller `tools/store/store_graphics.py` ile üretilir (dosyanın başında nasıl
çalıştırılacağı yazıyor). Türkçe girişe `tr`, İngilizce girişe `en` klasörünü yükle.
