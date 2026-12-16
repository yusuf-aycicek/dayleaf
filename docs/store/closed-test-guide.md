# Kapalı test rehberi

Kişisel (bireysel) geliştirici hesaplarında Google Play, uygulamayı herkese açmadan
önce bir **kapalı test** ister: **en az 12 test kullanıcısı**, **14 gün boyunca
kesintisiz** teste katılmış olmalı. Bu süre dolunca Play Console'da "Üretime erişim
başvurusu" (Apply for production) açılır.

Bu belge sırayla: kanalı oluşturma, AAB yükleme, testçileri ekleme, davet bağlantısı,
testçilerin katılması ve 12 kişi / 14 gün kuralının takibi.

## 0. Hazırlık

- İmzalı AAB: `build/app/outputs/bundle/release/app-release.aab`
  (`flutter build appbundle --release --split-debug-info=build/debug-symbols`; imzalama için `android/key.properties`
  gerekir, bkz. `docs/guides.tr.md`). Debug anahtarıyla imzalı bir AAB Play'e
  yüklenemez.
- "Uygulama içeriği" formları: [play-console-answers.md](play-console-answers.md).
  Bunlar bitmeden yayın incelemeye gönderilemez.
- Mağaza girişi (ad, açıklamalar, simge, öne çıkan görsel, ekran görüntüleri):
  `docs/store-listing.md` ve `docs/store/`.

## 1. Kapalı test kanalını oluşturma

1. Play Console → uygulamayı seç → sol menüde **Test et ve yayınla → Test →
   Kapalı test** (Testing → Closed testing).
2. Hazır gelen **Alpha** kanalını kullan ya da **Kanal oluştur** ile yeni bir kanal aç
   (ad örneği: `kapali-test`).
3. **Ülkeler / bölgeler** sekmesinde testçilerinin bulunduğu ülkeleri ekle (en azından
   Türkiye).

## 2. Testçi listesini ekleme

1. Kanalın **Test kullanıcıları** (Testers) sekmesi → **E-posta listesi oluştur**.
2. Liste adı: örneğin `Dayleaf testçileri`.
3. Testçilerin **Google Play'de kullandıkları Gmail adreslerini** ekle (virgülle ya da
   satır satır; CSV de yüklenebilir). Adres, telefondaki Play Store hesabıyla aynı
   olmalı; başka bir adres yazılırsa katılım sayılmaz.
4. **12'den fazla** kişi ekle (ör. 15–20). Bazıları katılmayı unutur ya da uygulamayı
   siler; 12'nin altına düşmek 14 günü geçersiz kılabilir.
5. Listeyi kaydet ve kanalda listenin yanındaki kutunun **işaretli** olduğunu kontrol et.
6. **Geri bildirim URL'si ya da e-posta adresi** alanına kendi iletişim adresini yaz.

## 3. AAB'yi yükleme ve sürümü yayınlama

1. Kanalda **Yeni sürüm oluştur** (Create new release).
2. **Play Uygulama İmzalama**: ilk yüklemede Google'ın uygulama imzalama anahtarını
   yönetmesini kabul et (önerilen). Senin `.jks` dosyan bundan sonra yalnızca
   **yükleme anahtarı** (upload key) olur.
3. `app-release.aab` dosyasını sürükle. Sürüm adı otomatik gelir: `1.0.0 (1)`.
4. **Sürüm notları** (tr-TR ve en-US), örnek:
   - tr: `İlk test sürümü. Her gün yeni duvar kağıdı, 20 ilgi alanı, 50 stil.`
   - en: `First test release. A new wallpaper every day, 20 interests, 50 styles.`
5. **İleri → Kaydet → İncelemeye gönder** (Send for review). İlk inceleme birkaç saat
   ile birkaç gün sürebilir. Sonraki her yükleme için `versionCode` artmalı
   (`pubspec.yaml`: `1.0.0+2`, `1.0.1+3` ...).

## 4. Davet bağlantısını paylaşma

1. Sürüm onaylanınca kanalın **Test kullanıcıları** sekmesinde **Bağlantıyı kopyala**
   (Copy link) çıkar. Bağlantı şöyle görünür:
   `https://play.google.com/apps/testing/com.yusufaycicek.dayleaf`
2. Bu bağlantıyı aşağıdaki WhatsApp mesajıyla gönder. Bağlantı yalnızca listedeki
   e-posta adresleri için çalışır.

## 5. Testçilerin katılması (testçiye anlatılacak adımlar)

1. Telefonda, Play Store'da kullandığın Google hesabıyla bağlantıyı aç.
2. **Test kullanıcısı ol** (Become a tester) düğmesine dokun.
3. Sayfadaki **Google Play'den indir** bağlantısıyla Dayleaf'i yükle. (Uygulama
   aramada çıkmayabilir; bağlantıdan gir.)
4. Uygulamayı aç, kurulumu bitir.
5. **14 gün boyunca silme.** Arada bir açmak yeterli. Katılımdan çıkma
   (Leave the program) da sayımı bozar.

Yaygın sorunlar: "Uygulama bulunamadı" → hesap listede yok ya da başka hesapla
girilmiş. "Test kullanıcısı ol" düğmesi yok → sürüm henüz onaylanmamış.

## 6. 12 kişi / 14 gün kuralını takip etme

- 14 günlük süre, **12. testçinin katıldığı** günden itibaren işler. Daha önce katılan
  kişiler süreyi öne çekmez.
- Play Console'da: **Kapalı test → kanal → Test kullanıcıları** sekmesinde katılan
  testçi sayısı görünür. Ayrıca **Kontrol paneli** (Dashboard) sayfasındaki
  "Üretime erişim" kartı kaç testçinin kaç gündür katıldığını gösterir.
- Kendi tablon: aşağıdaki gibi basit bir liste tut. Her 2–3 günde bir Console'daki
  sayıyla karşılaştır; düşüş varsa kime yazacağını bilirsin.

| # | Ad | Gmail adresi listede | Katıldı (tarih) | Yükledi | Not |
|---|---|---|---|---|---|
| 1 | | ☐ | | ☐ | |
| ... | | | | | |
| 15 | | ☐ | | ☐ | |

- Takvime iki hatırlatma koy: 12. katılım + 7. gün ("herkes hâlâ yüklü mü?") ve
  12. katılım + 14. gün ("üretim başvurusu").
- Süre boyunca en az bir küçük güncelleme yüklemek (ör. testçi geri bildirimiyle bir
  düzeltme) ve geri bildirimleri not etmek faydalıdır: üretim başvurusunda Google
  "test sırasında ne öğrendin, ne değiştirdin" diye sorar.

## 7. Üretime erişim başvurusu

14 gün dolunca **Kontrol paneli → Üretime erişim başvurusu**. Sorular: testçileri nasıl
buldun, ne geri bildirim aldın, uygulamada ne değişti, uygulama kime yönelik.
Cevapları test sırasında tuttuğun notlardan yaz. Onaydan sonra **Üretim** kanalında
aynı AAB'den (ya da yenisinden) sürüm oluşturulur.

## WhatsApp davet mesajı (tr)

```
Selam! Dayleaf adında küçük bir Android uygulaması yaptım: her gün telefonuna seçtiğin konuda (İngilizce kelime, yazılım ipucu, genel kültür...) yeni bir duvar kağıdı koyuyor. İnternetsiz çalışıyor, reklam yok, veri toplamıyor.

Google Play yayından önce 12 kişinin 14 gün test etmesini istiyor. Bana yardım eder misin? 🙏

1) Bu bağlantıyı telefonda, Play Store'daki Gmail hesabınla aç: <BAĞLANTI>
2) "Test kullanıcısı ol"a dokun, sonra Dayleaf'i yükle.
3) 14 gün silme, arada bir aç yeter.

Bunun için bana Play Store'da kullandığın Gmail adresini yazman lazım. Teşekkürler!
```
