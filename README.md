# DC Motorlu Konveyör Bant Hız Kontrolü

Banta ürün düştüğünde artan yüke rağmen bant hızını 0,5 m/s'de tutan bir kontrolcünün modellenmesi, tasarımı ve testi. Otomatik Kontrol dersi projesi, tamamı simülasyon ortamında (MATLAB / Simulink).

> **English summary:** Speed control of a DC-motor-driven conveyor belt. The plant is modelled from first principles, P, PI and I-P controllers are designed and compared, and the final design is tested in Simulink with actuator saturation, anti-windup, Coulomb friction, encoder quantization and discrete-time execution. Simulation only.

![Ürün banta düştüğünde PI ve I-P cevabı (Simulink)](slayt/f_sim.png)

*Ürün t = 1 s'de banta düşüyor: I-P (turuncu) hız düşüşünü PI'ya (mavi) göre yaklaşık yarıya indiriyor ve daha hızlı toparlıyor.*

## Sonuçlar

Doğrusal model, 0,2 kg ürün:

| Ölçüt | Hedef | PI | I-P |
|---|---|---|---|
| Aşma | ≤ %5 | %0 | %0 |
| Yerleşme süresi (%2) | ≤ 0,5 s | 0,27 s | 0,23 s |
| Ürün düşünce hız düşüşü | ≤ %5 | %7,2 ✗ | **%3,4** |
| Toparlanma süresi | ≤ 0,3 s | 0,40 s ✗ | **0,14 s** |
| En büyük kontrol gerilimi | ≤ 12 V | 9,9 V | 8,7 V |
| Faz marjı | ≥ 45° | 89,8° | 81,7° |

Simulink'te doyma ve sürtünmeyle I-P'nin hız düşüşü %3,9; enkoder ölçümü de eklenince %5,0 (hedef sınırında).

## Yapılanlar

- **Modelleme:** Motorun elektriksel ve mekanik denklemleri, redüktör ve merdane üzerinden yansıyan yük, transfer fonksiyonları
- **Tasarım:** P, PI (kutup sıfırlama) ve I-P (kutup yerleştirme) kontrolcüleri
- **Kararlılık analizi:** Routh-Hurwitz, kök yer eğrisi, Bode ve faz marjı
- **Sağlamlık:** Sargı direnci ve ürün kütlesi için duyarlılık, örnekleme süresi etkisi
- **Simulink testleri:** 0–12 V doyma, anti-windup, Coulomb sürtünmesi, enkoder kuantalaması

## Sistem

12 V DC redüktörlü motor (JGB37-520, redüksiyon 6,25), 10 mm yarıçaplı merdane, enkoder geri beslemesi.

Kontrol yasası (I-P): `u = (Ki/s)·(v* − v) − Kp·v`, `Kp = 56,6`, `Ki = 868`

## Sınırlar

- Parametrelerin bir kısmı katalogdan türetildi, bir kısmı kabul değeri; donanım üzerinde ölçüm yapılmadı.
- Tasarım 0,2 kg ürün için. Düşüş hedefi nominal dirençte en fazla 0,29 kg'a kadar sağlanıyor.

## Çalıştırma

Gerekenler: MATLAB, Control System Toolbox, Simulink. Depo klasöründe sırayla:

```matlab
gun1_model            % model ve açık çevrim
gun2_kontrol          % P, PI ve kararlılık analizi
gun4_ip               % I-P tasarımı
gun5_duyarlilik       % duyarlılık ve ayrık zaman
agirlik_siniri        % en büyük ürün kütlesi
gun6_simulink_kur     % Simulink modelini kurar
gun6_simulink_test    % Simulink senaryoları
```

## Dosyalar

| Dosya / klasör | İçerik |
|---|---|
| `parametreler.m` | Tüm sistem parametreleri |
| `gun*.m`, `agirlik_siniri.m` | Analiz ve tasarım betikleri |
| `konveyor_model.slx` | Simulink modeli |
| `grafikler/` | Üretilen grafikler |
| [`slayt/konveyor_sunum.pdf`](slayt/konveyor_sunum.pdf) | Proje sunumu |
| [`SUNUM_ANLATIMI.md`](SUNUM_ANLATIMI.md) | Slayt slayt anlatım |
