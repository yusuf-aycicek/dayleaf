# Dayleaf 1.2.0 yol haritası

Dal: `feature/1.2.0`. Kurallar değişmez: uygulama tamamen çevrimdışıdır, `INTERNET` izni
yoktur, hiçbir veri toplanmaz. Aşağıdaki hiçbir özellik yeni bir `uses-permission` eklemez.
Her özellik 8 dilde çevrilir ve ayrı bir commit'tir.

Ortak parça: yerel `wallpaper_bridge` eklentisi. Widget, kutucuk, fotoğraf seçici ve dosya
açma Android tarafında burada yaşar; böylece arka plan motorunda da kullanılabilirler. Yeni
bir pub.dev paketi eklenmez.

## 1. Ana ekran widget'ı

**Tasarım.** Dart, günün içeriğini her seçtiğinde ya da uyguladığında küçük bir özet (başlık,
anlam, etiket, düğme yazıları) gönderir; Android bunu kendi tercih dosyasına yazar ve widget'ı
çizer. Widget kendi başına içerik seçmez, bu yüzden uygulamayla çelişemez. "Biliyorum"
dokunuşu, kelimenin kimliğini bekleyen işaretlere ekler ve düğmeyi hemen işaretli gösterir;
Dart, uygulama açılınca ya da arka plan görevi çalışınca bu işaretleri ilerlemeye işler.

```
┌──────────────────────────┐
│ B1 · İNGİLİZCE KELİME    │
│ resilient                │   karta dokun: uygulama açılır
│ dayanıklı, çabuk ...     │
│ [ ✓ Biliyorum ]          │   yalnızca işaretlenebilen içerikte
└──────────────────────────┘▒  krem kâğıt, mürekkep kenarlık, pembe gölge
```

**İzin.** Yok. **Riskler.** Widget en geç arka plan göreviyle yenilenir (gece yarısından sonra
birkaç saat dünün içeriği kalabilir). Widget'ta uygulamanın yazı tipi kullanılamaz, sistem
yazı tipi kullanılır.

## 2. Benim listem

**Tasarım.** `my_list` adında yerleşik bir kategori; içeriği paketten değil telefondaki
kayıttan gelir. Her madde bir metin ve isteğe bağlı bir açıklamadır. Seçici, stil ve
aralıklı tekrar diğer kelimelerle aynı kodu kullanır. Liste boşken sıra diğer ilgi alanlarına
geçer.

```
Benim listem                 [ + Ekle ]
┌──────────────────────────────────────┐
│ serendipity              [düzenle][sil]│
│ mutlu tesadüf                         │
└──────────────────────────────────────┘
[ İçe aktar ]  [ Dışa aktar ]
```

CSV: satır başına `metin,açıklama`; tırnaklı alanlar, `;` ve sekme ayırıcı da okunur. Aynı
madde iki kez eklenmez. Dosya, izin gerektirmeyen sistem dosya seçicisiyle açılır; dışa
aktarma sistem paylaşım menüsünü kullanır.

**İzin.** Yok. **Riskler.** Paketteki yazı tipleri Latin harfleriyle sınırlı; başka alfabeler
sistem yazı tipine düşer. Uzun metin duvar kâğıdına sığmaz: metin 120, açıklama 220 karakterle
sınırlı.

## 3. İlerleme

**Tasarım.** Bugün ekranının altında küçük bir kart; dokununca ayrıntı ekranı açılır.
"Öğrenilen", "Biliyorum" işaretli madde sayısıdır. "Gösterilen", bugüne kadarki yaprak
sayısıdır. Seri, yaprağı olan art arda gün sayısıdır; bugünün yaprağı henüz yoksa dün
üzerinden sayılır.

```
İlerleme
[ 12 gün seri ] [ 148 yaprak ] [ 31 kelime ]
Son 12 hafta
Pzt ▢▣▣▣▣▢▣▣▣▣▣▣     açık: yaprak yok
Sal ▢▣▣▣...            koyu: yaprak ve işaretleme
```

Ayarlar'daki "İlerlemeyi göster" kapatılınca kart gizlenir.

**İzin.** Yok. **Riskler.** Eski sürümde toplam sayaç yoktu; ilk değer geçmiş kaydından
(en çok 365) alınır. Kayıt en çok 730 yaprak
tuttuğu için seri de bu kadar geriye sayılabilir. İşaretleme günleri 1.2.0'dan itibaren bilinir.

## 4. Günde iki değişim

**Tasarım.** Ayarlar'da "Günde iki yaprak" anahtarı, varsayılan kapalı. Açıkken 18.00'e kadar
sabah, sonra akşam yaprağı seçilir. Geçmiş kaydına `slot` eklenir (0 sabah, 1 akşam); eski
kayıtlar sabah sayılır. Kategori sırası iki yaprağı ayrı adım sayar.

**İzin.** Yok (kesin zamanlı alarm kullanılmaz). **Riskler.** Android tam saatinde iş
çalıştırmayı garanti etmez. Açıkken görev 6 yerine 3 saatte bir uyanır; akşam yaprağı 18.00 ile
yaklaşık 21.00 arasında gelir, uygulama açılırsa hemen.

## 5. Kendi fotoğrafın

**Tasarım.** Ayarlar'da "Kendi fotoğrafın". Android fotoğraf seçicisi (13+), eskilerde sistem
belge seçicisi. Seçilen fotoğraf küçültülüp uygulamanın Android yedeğine
girmeyen özel klasörüne kopyalanır; özgün dosyaya
bir daha erişilmez. Çizimde fotoğraf ekranı kaplar, bulanıklaştırılır ve koyu bir katmanla
örtülür. Yazı, en açık fotoğrafta bile 4,5:1 kontrastı geçen sabit bir açık renk paletiyle
yazılır; bu, bembeyaz bir fotoğrafla testte denetlenir.

```
Kendi fotoğrafın            [ Seç ]
Bulanık ve karartılmış arka plan olur; telefonundan çıkmaz.
(seçiliyse)  [ Değiştir ]  [ Kaldır ]
```

**İzin.** Yok. **Riskler.** Fotoğraf açıkken stil yalnızca yazı düzenini ve yazı tipini
belirler. Gizlilik politikasına, fotoğrafın telefonda kaldığını söyleyen bir cümle eklenir.

## 6. Hızlı Ayarlar kutucuğu

**Tasarım.** "Yeni yaprak" kutucuğu. Günün duvar kâğıdı henüz uygulanmadıysa onu uygular;
uygulandıysa aynı içeriği başka bir stille yeniden uygular. İş, `JobService` içinde arka plan
Flutter motoruyla yapılır. Kutucuğa uzun basınca uygulama açılır.

**İzin.** Uygulamanın istediği yeni izin yok; servisler `BIND_QUICK_SETTINGS_TILE` ve
`BIND_JOB_SERVICE` ile yalnızca sisteme açıktır. **Riskler.** Motorun açılması birkaç saniye
sürer. Pil tasarrufunda sistem işi geciktirebilir.

## Sürüm

`versionCode 5` (4, 1.1.2 düzeltme sürümünde kullanıldı), `versionName 1.2.0`. Bu dalda AAB üretilmez ve Play'e yükleme yapılmaz.
