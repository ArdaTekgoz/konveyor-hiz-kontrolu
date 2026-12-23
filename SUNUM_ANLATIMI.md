# Sunum anlatımı: DC motorlu konveyör bant hız kontrolü

Her slaytın görseli ve altında anlatımı var.

**Hikâye:** Banta ürün düşünce hız bozulmasın. Sorun ve hedef (1–2), model (3–4), basit çözümler yetmiyor (5), kararlılık (6), daha iyi çözüm I-P (7), gerçekçi testler (8), sonuç ve sınırlar (9).

---

## 1. Başlık ve tasarım hedefleri (~1 dk)

![Slayt 1](slayt/onizleme/Slayt1.PNG)

| Hedef | Anlamı |
|---|---|
| Aşma ≤ %5 | Hız 0,5'i geçip fazla zıplamasın |
| ts (%2) ≤ 0,5 s | Hız 0,5 s içinde hedefin ±%2'sine girsin |
| Kalıcı hata 0 | Sonunda tam 0,5 m/s'de dursun |
| Düşüş ≤ %5 | Ürün düşünce hız en az 0,475 m/s kalsın |
| Toparlanma ≤ 0,3 s | Düşüşten 0,3 s içinde geri dönsün |
| u 0–12 V, PM ≥ 45° | Sürücü sınırı ve kararlılık payı |

**Söylenecek:** "Bant 0,5 m/s ile gidiyor. Üstüne ürün düşünce motor yükü artıyor ve hız düşüyor. Biz bu düşüşü kontrolcüyle sınırlamak istiyoruz. Hedeflerimiz bunlar."

---

## 2. Sistem ve blok diyagramı (~1 dk)

![Slayt 2](slayt/onizleme/Slayt2.PNG)

Sinyal yolu: referans hız → kontrolcü → sürücü (0–12 V) → DC motor → redüktör (N = 6,25) → merdane (r = 0,01 m) → bant hızı. Ürün, motor miline gelen bir **bozucu tork** olarak girer. Enkoder hızı ölçüp geri besler.

**Söylenecek:** "Ürünü bir bozucu olarak modelledik. Kontrolcü ürünü görmez, sadece hızın düştüğünü görür ve gerilimi artırır."

---

## 3. Model: iki denklem ve yansıyan yük (~1,5 dk)

![Slayt 3](slayt/onizleme/Slayt3.PNG)

- **Elektrik (Kirchhoff):** `L·di/dt + R·i = Va − K·ωm`. Uygulanan gerilimden zıt EMK çıkar, kalan devreyi sürer.
- **Mekanik (Newton):** `Jeq·dωm/dt + beq·ωm = K·i − TL′`. Motor torku yükü ve sürtünmeyi yener.
- **Hız bağıntısı:** `v = (r/N)·ωm`.

Kartlar:
- **Jeq = 3,9·10⁻⁶ kg·m²:** Yük ataleti redüktörden **N²'ye bölünerek** (≈39) geçer. Jeq'in yalnız %23'ü yükten gelir.
- **TL′ = 2,8·10⁻³ N·m:** Sürtünme kuvveti μ·m·g = 0,4·0,2·9,81 = 0,78 N, motor miline `μ·m·g·r/(η·N)` olarak taşınır.
- **K = 0,0175 V·s/rad:** Tork sabiti ve zıt EMK sabiti SI'da aynı sayıdır. Katalogdaki yüksüz hız ve akımdan türetildi.

L, Jm, bL ve μ **kabul değeridir**. Sorulursa saklamıyoruz.

---

## 4. Açık çevrim: sorunun kendisi (~1 dk)

![Slayt 4](slayt/onizleme/Slayt4.PNG)

Kontrolcü yok, motora sabit 6,4 V veriliyor. Ürün t = 1 s'de düşünce hız 0,5'ten 0,376'ya iniyor ve orada kalıyor: **%25 düşüş**.

- **τ = 108 ms:** Mekanik zaman sabiti. Hız yaklaşık 4τ ≈ 0,43 s'de oturur.
- **Kdc = 0,078 (m/s)/V:** DC kazanç. 0,5 / 0,078 ≈ 6,4 V.
- **Kutuplar −9,3 ve −3325 rad/s:** Elektrik kutbu (0,3 ms) çok hızlı, sistem yaklaşık birinci derece: `G ≈ Kdc/(τs+1)`.

**Söylenecek:** "Kontrol olmazsa ürün düşünce hız yüzde 25 kaybediyor. Hedefimiz bunu yüzde 5'in altına çekmek."

---

## 5. P yetmez, PI kalıcı hatayı siler (~1 dk)

![Slayt 5](slayt/onizleme/Slayt5.PNG)

- **P (Kp = 20):** Hız 0,30'da kalır. Hata 1/(1+Kp·Kdc) = **%39**. P kontrolün gerilim üretmesi için hata gerekir.
- **PI:** İntegral, hata sıfırlanana kadar gerilimi artırır.
- **Tasarım (kutup sıfırlama):** `Ki/Kp = 1/τ`, `τcl = 0,07 s`, `Kp = τ/(Kdc·τcl) = 19,8`, `Ki = 184`. Aşma %0, ts = 0,27 s.
- **Sorun:** Ürün düşünce **%7,2 düşüş**, **0,40 s toparlanma**. τcl = 0,05 s denendi: düşüş %5,9, ama gerilim 13,9 V ile sürücü doyuyor.

**Söylenecek:** "PI referans takibinde iyi ama bozucu reddinde yetersiz."

---

## 6. Kararlılık (~1 dk)

![Slayt 6](slayt/onizleme/Slayt6.PNG)

- **Routh:** `0 < Ki < a₂(a₁+k·Kp)/(a₃·k)`. Kp = 19,8 için Ki < 109 000. Bizim Ki = 184.
- **Kök yer eğrisi:** Kp artsa da kutuplar sol yarı düzlemde kalır.
- **Bode:** Kesim frekansı 14,3 rad/s, **faz marjı 89,8°** (hedef ≥ 45°). Faz −180°'yi geçmediği için kazanç marjı sonsuz.

---

## 7. I-P: düşüş hedefini sağlayan çözüm (~1,5 dk)

![Slayt 7](slayt/onizleme/Slayt7.PNG)

`u = (Ki/s)·(v* − v) − Kp·v`

- PI'da oransal kol hataya bakar, referans basamağında gerilim sıçrar.
- I-P'de oransal kol **yalnız ölçülen hıza** bakar. Sıçrama olmaz, bu yüzden Kp büyük seçilebilir.
- Bozucu gelince hız düşer, büyük Kp bunu hızla bastırır.
- Tasarım: ζ = 1, ωn = 25 rad/s → `Kp = (2ζωnτ − 1)/Kdc = 56,6`, `Ki = ωn²τ/Kdc = 868`.
- Sonuç: düşüş **%3,4**, toparlanma **0,14 s**.

---

## 8. Simulink: gerçekçi testler (~1 dk)

![Slayt 8](slayt/onizleme/Slayt8.PNG)

- **Doyma ve sürtünme açıkken:** I-P düşüşü **%3,9**, PI'dan belirgin iyi.
- **Anti-windup (v* = 0,85 m/s):** Kapalıyken integral birikir, aşma %7,2. Açıkken %0. Mantık: gerilim doymuşsa integrali dondur.
- **Ts = 20 ms:** Düşüş %4,6, gerilim 11,2 V. 10 ms rahat.
- **Enkoder:** 1 sayım 0,023 m/s. Gerilimde ≈1,3 V titreşim, düşüş %5,0'a çıkıyor (sınırda).

---

## 9. Sonuç, sınırlar, sonraki adım (~1 dk)

![Slayt 9](slayt/onizleme/Slayt9.PNG)

- I-P tüm hedefleri geçiyor. PI düşüş ve toparlanmada kalıyor.
- Düşüş, ürün kütlesiyle doğrusal artıyor. Tasarım 0,2 kg için. **%5 sınırı R = 10 Ω'da 0,29 kg, R = 12 Ω'da 0,25 kg.**
- Sonraki adım donanım: R, K, τ ölçülür, modelle karşılaştırılır, kontrolcü yeniden ayarlanır.

---

## Jürinin sorabileceği sorular

1. **Neden PI yerine I-P?** I-P'de oransal kol referans basamağını görmez, gerilimi doyurmadan Kp büyütülebilir.
2. **Ürün ağırlaşırsa?** Düşüş doğrusal artar, %5 sınırı 0,29 kg'da (R = 10 Ω).
3. **Parametreler gerçek mi?** R, K, η katalogdan türetildi. L, Jm, bL, μ kabul değeri.
4. **Neden %3,4 ve %3,9 farklı?** Simulink'te Coulomb sürtünmesi ve doyma var, analitik model doğrusal.
5. **Faz marjı neden bu kadar büyük?** İkinci kutup 3325 rad/s'de, kesim frekansının çok ötesinde.
6. **Anti-windup neden gerekli?** Gerilim 12 V'ta doyunca integral birikmeye devam eder ve aşmaya yol açar.
