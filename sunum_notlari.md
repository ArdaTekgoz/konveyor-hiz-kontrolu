# Sunum notları: bilinen sınırlar

## Ürün kütlesi sınırı (I-P tasarımı)

Kazançlar nominal modelden (R = 10 Ω, ürün 0,2 kg) hesaplandı ve sabit tutuldu: Kp = 56,6, Ki = 868.

- Ürün düşünce hız düşüşü hedefi (≤ %5) en fazla şu kütlelere kadar sağlanıyor (doğrusal model, doymasız):

| Sargı direnci R | En büyük ürün kütlesi |
|---|---|
| 8 Ω | 0,35 kg |
| 10 Ω (nominal) | 0,29 kg |
| 12 Ω | 0,25 kg |

- Bu sınırın üstünde (ör. 0,4 kg) düşüş %5,6–%7,7. Kararlılık, aşma, yerleşme süresi, faz marjı ve u ≤ 12 V yine sağlanıyor. Yalnız düşüş hedefi aşılıyor.
- Neden: bozucu torku ürün kütlesiyle doğru orantılı (TL' = μ·m·g·r/(η·N)). Kütle iki katına çıkınca düşüş de yaklaşık iki katına çıkıyor.
- Çözüm yok (bilinçli karar): tasarım 0,2 kg nominal kütle için yapıldı, sınır sunumda açıkça belirtilir. Daha ağır ürün için kazançlar (ωn) yeniden ayarlanmalı.

## Diğer sınırlar

- Sayılar katalog değeri veya kabul (R, L, Jm, η, bL, μ).
- Tasarım tabloları doğrusal, doymasız modelden. Doyma, Coulomb sürtünmesi ve enkoder kuantalaması Simulink'te sınandı (aşağıda).
- Ayrık zamanda Ts = 10 ve 20 ms uygun. Ts = 50 ms'de aşma %26'ya çıkıyor (PM 26°).

## Simulink bulguları (konveyor_model.slx, Ts = 10 ms, doyma 0-12 V, Coulomb Tc = 5e-4 N·m)

- I-P: aşma %0, ts 0,20 s, düşüş %3,9, toparlanma 0,13 s, u en çok 9,8 V. PI (tcl = 0,07): düşüş %7,6, toparlanma 0,38 s. Sonuç doğrusal analizle uyumlu; PI hedefi (düşüş ≤ %5) yine karşılamıyor.
- Doyma ve Coulomb sürtünmesi I-P sonucunu değiştirmiyor (düşüş %3,9). Kalıcı u: ürün öncesi ≈ 6,7 V, sonrası ≈ 8,3 V.
- Anti-windup (kenetleme): v* = 0,5 m/s'de fark yok (u 12 V'a çok kısa değiyor). v* = 0,85 m/s zorlama testinde AW kapalıyken aşma %7,2, ts 1,0 s; AW açıkken aşma %0, ts 0,39 s.
- 12 V ile ürün varken tutulabilen en yüksek hız yaklaşık 0,8 m/s. 0,85 m/s referansı ürün gelince tutulamaz (fiziksel sınır, kontrolcü sınırı değil).
- Enkoder (275 sayım/tur, Ts = 10 ms): bir sayım ≈ 0,023 m/s. u'da tepeden tepeye ≈ 1,3 V titreşim. Hareketli ortalama (4 örnek) u titreşimini azaltıyor (std 0,39 → 0,20 V) ama gecikme getirip düşüşü artırıyor (%5,0 → %7,0); gerçek hız titreşimi zaten çok küçük (std ≈ 0,0025 m/s). Bu simülasyonda hareketli ortalama gereksiz.
