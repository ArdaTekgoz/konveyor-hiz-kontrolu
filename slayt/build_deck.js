// Otomatik Kontrol projesi sunumu: DC motorlu konveyör bant hız kontrolü (9 slayt, 10 dk)
const fs = require("fs");
const path = require("path");
const pptxgen = require("pptxgenjs");
// İsteğe bağlı: tema renklerini uygulamak için apply_theme.js içeren klasör (PPTX_SKILL_DIR).
const SK = process.env.PPTX_SKILL_DIR;
const applyTheme = SK ? require(require("path").resolve(SK, "scripts/apply_theme.js")).applyTheme : null;

const veri = JSON.parse(fs.readFileSync(path.join(__dirname, "veri.json"), "utf8"));
const png = (ad) => path.join(__dirname, ad);
function imgSize(file) {               // PNG başlığından genişlik/yükseklik
  const b = fs.readFileSync(file);
  return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
}
function fit(file, maxW, maxH) {        // oranı koruyarak kutuya sığdır
  const { w, h } = imgSize(file);
  const k = Math.min(maxW / w, maxH / h);
  return { w: w * k, h: h * k };
}

// ---------- Tema ----------
const THEME = {
  name: "Konveyor",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1B2433", lt1: "FFFFFF", dk2: "0F1B2D", lt2: "F3F5F8",
    accent1: "E67E22", accent2: "2D6CDF", accent3: "1F8A9E",
    accent4: "2E8B57", accent5: "C0392B", accent6: "7F8C8D",
    hlink: "2D6CDF", folHlink: "7F8C8D",
  },
};
const HEX = { navy: "0F1B2D", ink: "1B2433", muted: "5B6676", tint: "F3F5F8", border: "D9DEE5",
  orange: "E67E22", blue: "2D6CDF", teal: "1F8A9E", green: "2E8B57", red: "C0392B", gray: "7F8C8D" };

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";            // 13.33 x 7.5
pres.title = "DC motorlu konveyör bant hız kontrolü";
pres.author = "Otomatik Kontrol projesi";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;
const SW = 13.333, M = 0.6;

// ---------- Yerleşimler ----------
pres.defineSlideMaster({
  title: "KOYU",
  background: { color: HEX.navy },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.7, y: 1.5, w: 6.9, h: 2.3, fontFace: "Cambria", fontSize: 44, bold: true, color: "FFFFFF", align: "left", valign: "top", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.7, y: 3.95, w: 6.9, h: 1.2, fontFace: "Calibri", fontSize: 20, color: "CADCFC", align: "left", valign: "top", margin: 0 }, text: "" } },
  ],
});
pres.defineSlideMaster({
  title: "ACIK",
  background: { color: "FFFFFF" },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: M, y: 0.35, w: SW - 2 * M, h: 0.85, fontFace: "Cambria", fontSize: 32, bold: true, color: HEX.navy, align: "left", valign: "middle", margin: 0 }, text: "" } },
  ],
  slideNumber: { x: SW - 1.0, y: 7.0, w: 0.5, h: 0.3, fontFace: "Calibri", fontSize: 11, color: HEX.gray, align: "right" },
});

// ---------- Yardımcılar ----------
function kart(s, ad, x, y, w, h, fill) {
  s.addShape(pres.ShapeType.roundRect, { x, y, w, h, rectRadius: 0.08, fill: { color: fill || HEX.tint }, line: { color: fill || HEX.tint, width: 0 }, objectName: ad });
}
const nb = (x) => (typeof x === "string" ? x.replace(/(\d) (V|ms|s|m\/s|rad\/s|kg|N|A|Ω|mm|rpm|dk)(?![\wçğıöşü])/g, "$1\u00A0$2") : x);
function metin(s, ad, text, o) {
  text = nb(text);
  s.addText(text, Object.assign({ isTextBox: true, objectName: ad, margin: 0, fontFace: "Calibri", fontSize: 16, color: HEX.ink, valign: "top" }, o));
}
function stat(s, ad, x, y, w, h, buyuk, etiket, renk) {
  kart(s, ad + "_kart", x, y, w, h);
  metin(s, ad + "_sayi", buyuk, { x: x + 0.2, y: y + 0.12, w: w - 0.4, h: 0.62, fontFace: "Cambria", fontSize: 28, bold: true, color: renk || HEX.navy, valign: "middle" });
  metin(s, ad + "_etiket", etiket, { x: x + 0.2, y: y + 0.78, w: w - 0.4, h: h - 0.88, fontSize: 14, color: HEX.muted });
}
function ok(s) { return s; }
function notlar(s, kim, sure, maddeler) {
  s.addNotes("Süre: " + sure + "\n\n" + maddeler.map((m) => "• " + m).join("\n"));
}
function ok_(t) { return { text: "✔ " + t, options: { color: HEX.green, bold: true } }; }
function kotu_(t) { return { text: "✘ " + t, options: { color: HEX.red, bold: true } }; }

// =====================================================================
// 1) Başlık ve problem
// =====================================================================
{
  const s = pres.addSlide({ masterName: "KOYU" });
  s.addText("DC motorlu konveyör bant hız kontrolü", { placeholder: "title" });
  s.addText("Ürün düşünce hızı koruyan I-P kontrolcü. MATLAB ve Simulink ile tasarım ve test.", { placeholder: "body" });
  metin(s, "problem", "Ürün düşünce hız düşer. Hedef: 0,5 m/s sabit hız.", { x: 0.7, y: 5.4, w: 6.9, h: 0.5, fontSize: 20, bold: true, color: "FFFFFF" });
  metin(s, "alt_bilgi", "Otomatik Kontrol projesi · Aralık 2026", { x: 0.7, y: 6.75, w: 6.9, h: 0.3, fontSize: 13, color: "8FA3BF" });

  // Hedef tablosu (açık kart)
  kart(s, "hedef_kart", 8.1, 0.9, 4.65, 5.7, "FFFFFF");
  metin(s, "hedef_baslik", "Tasarım hedefleri", { x: 8.4, y: 1.1, w: 4.0, h: 0.5, fontFace: "Cambria", fontSize: 22, bold: true, color: HEX.navy, valign: "middle" });
  const hedefler = [
    ["Aşma", "≤ %5"], ["Yerleşme süresi (%2)", "≤ 0,5 s"], ["Kalıcı hata", "0"],
    ["Ürün düşünce hız düşüşü", "≤ %5"], ["Toparlanma", "≤ 0,3 s"],
    ["Kontrol işareti", "0–12 V"], ["Faz marjı", "≥ 45°"],
  ];
  hedefler.forEach((h, i) => {
    const y = 1.75 + i * 0.64;
    s.addShape(pres.ShapeType.line, { x: 8.4, y: y, w: 4.05, h: 0, line: { color: HEX.border, width: 0.75 }, objectName: "hedef_cizgi" + i });
    metin(s, "hedef_ad" + i, h[0], { x: 8.4, y: y + 0.08, w: 2.7, h: 0.5, fontSize: 16, valign: "middle" });
    metin(s, "hedef_deger" + i, h[1], { x: 11.1, y: y + 0.08, w: 1.35, h: 0.5, fontSize: 18, bold: true, color: HEX.blue, align: "right", valign: "middle" });
  });
  notlar(s, "A", "1 dk", [
    "Konveyörde ürün düşünce hız düşer; sabit hız gerekir.",
    "Konu hocadan onaylı (17 Aralık). Fiziksel sistem yok: model ve kontrol simülasyonda.",
    "Sağdaki tablo tüm sunumun ölçüt listesi; sonuç slaytında bunlara tek tek dönüyoruz.",
  ]);
}

// =====================================================================
// 2) Sistem
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK", sectionTitle: undefined });
  s.addText("Sistem: tek döngüde hız kontrolü", { placeholder: "title" });

  const by = 2.15, bh = 1.0, cy = by + bh / 2;
  const kutu = (ad, x, w, satir1, satir2, fill, renk) => {
    s.addShape(pres.ShapeType.roundRect, { x, y: by, w, h: bh, rectRadius: 0.08, fill: { color: fill }, line: { color: fill, width: 0 }, objectName: ad });
    s.addText([{ text: satir1, options: { bold: true, fontSize: 16, breakLine: true } }, { text: satir2, options: { fontSize: 13 } }],
      { x, y: by, w, h: bh, align: "center", valign: "middle", color: renk, fontFace: "Calibri", margin: 0.05, isTextBox: true, objectName: ad + "_metin" });
  };
  const ok_cizgi = (ad, x1, y1, x2, y2, ok = true) => {
    s.addShape(pres.ShapeType.line, { x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.abs(x2 - x1), h: Math.abs(y2 - y1),
      flipH: x2 < x1, flipV: y2 < y1, line: { color: HEX.muted, width: 1.75, endArrowType: ok ? "triangle" : "none" }, objectName: ad });
  };
  kutu("kutu_ref", 0.6, 1.5, "Referans", "v* = 0,5 m/s", HEX.tint, HEX.ink);
  s.addShape(pres.ShapeType.ellipse, { x: 2.45, y: cy - 0.25, w: 0.5, h: 0.5, fill: { color: "FFFFFF" }, line: { color: HEX.muted, width: 1.75 }, objectName: "toplam" });
  metin(s, "toplam_arti", "+", { x: 2.2, y: cy - 0.45, w: 0.3, h: 0.3, fontSize: 16, bold: true, align: "center" });
  metin(s, "toplam_eksi", "−", { x: 2.78, y: cy + 0.3, w: 0.3, h: 0.3, fontSize: 18, bold: true, align: "center" });
  kutu("kutu_kontrol", 3.3, 1.9, "Kontrolcü", "Simulink, Ts = 10 ms", HEX.orange, "FFFFFF");
  kutu("kutu_surucu", 5.6, 1.6, "Sürücü", "0–12 V (PWM ort.)", HEX.tint, HEX.ink);
  kutu("kutu_motor", 7.6, 2.2, "DC motor + redüktör", "JGB37-520, 1 : 6,25", HEX.blue, "FFFFFF");
  kutu("kutu_bant", 10.2, 2.5, "Merdane ve bant", "r = 10 mm, v çıkışı", HEX.teal, "FFFFFF");
  ok_cizgi("ok1", 2.1, cy, 2.45, cy); ok_cizgi("ok2", 2.95, cy, 3.3, cy); ok_cizgi("ok3", 5.2, cy, 5.6, cy);
  ok_cizgi("ok4", 7.2, cy, 7.6, cy);  ok_cizgi("ok5", 9.8, cy, 10.2, cy);
  metin(s, "et_e", "e", { x: 2.95, y: cy - 0.4, w: 0.35, h: 0.3, fontSize: 14, italic: true, align: "center" });
  metin(s, "et_u", "u", { x: 5.2, y: cy - 0.4, w: 0.4, h: 0.3, fontSize: 14, italic: true, align: "center" });
  metin(s, "et_va", "Va", { x: 7.2, y: cy - 0.4, w: 0.4, h: 0.3, fontSize: 14, italic: true, align: "center" });
  metin(s, "et_w", "ωm", { x: 9.8, y: cy - 0.4, w: 0.4, h: 0.3, fontSize: 14, italic: true, align: "center" });
  // Bozucu: ürün
  metin(s, "urun_et", "Ürün düşer: bozucu tork TL′", { x: 8.2, y: 1.38, w: 3.15, h: 0.3, fontSize: 14, bold: true, color: HEX.red, align: "right" });
  ok_cizgi("ok_urun", 11.45, 1.72, 11.45, by);
  // Geri besleme: enkoder
  s.addShape(pres.ShapeType.roundRect, { x: 5.9, y: 3.85, w: 3.2, h: 0.7, rectRadius: 0.08, fill: { color: HEX.tint }, line: { color: HEX.tint, width: 0 }, objectName: "kutu_enkoder" });
  s.addText("Enkoder: 275 sayım/tur, hız tahmini", { x: 5.9, y: 3.85, w: 3.2, h: 0.7, align: "center", valign: "middle", fontSize: 14, bold: true, color: HEX.ink, fontFace: "Calibri", margin: 0.05, isTextBox: true, objectName: "kutu_enkoder_metin" });
  ok_cizgi("gb1", 11.45, by + bh, 11.45, 4.2, false);
  ok_cizgi("gb2", 11.45, 4.2, 9.1, 4.2);
  ok_cizgi("gb3", 5.9, 4.2, 2.7, 4.2, false);
  ok_cizgi("gb4", 2.7, 4.2, 2.7, cy + 0.25);
  metin(s, "et_v", "v", { x: 11.55, y: 3.55, w: 0.4, h: 0.3, fontSize: 14, italic: true });

  // Parametre kartları
  const kartlar = [
    ["Motor", "12 V, 1000 rpm, enkoderli. Yüksüz 960 rpm, durma akımı 1,2 A"],
    ["Merdane ve bant", "2 merdane, ⌀ 20 mm, 0,05 kg. Bant 0,10 kg"],
    ["Ürün", "Küçük kutu, 0,20 kg, sürtünme μ = 0,4"],
    ["Referans", "0,5 m/s: yüksüz 1,0 m/s'nin yarısı, gerilim payı kalır"],
  ];
  kartlar.forEach((k, i) => {
    const w = 2.85, x = M + i * (w + 0.243);
    kart(s, "param_kart" + i, x, 5.0, w, 1.65);
    metin(s, "param_baslik" + i, k[0], { x: x + 0.2, y: 5.12, w: w - 0.4, h: 0.35, fontFace: "Cambria", fontSize: 17, bold: true, color: HEX.navy });
    metin(s, "param_metin" + i, k[1], { x: x + 0.2, y: 5.52, w: w - 0.4, h: 1.05, fontSize: 14, color: HEX.ink });
  });
  metin(s, "dipnot", "Fiziksel sistem yok: her parça bir model. Sayılar katalog değeri veya kabuldür.", { x: M, y: 6.8, w: 10, h: 0.3, fontSize: 12, color: HEX.muted });
  notlar(s, "A", "1 dk", [
    "Çizim gerçek sistemi gösteriyor; bu aşamada her parça bir model.",
    "Sürücü: 0–12 V ideal kaynak. Enkoder: kuantalama bloğu. Kontrolcü Simulink'te çalışıyor.",
    "0,5 m/s seçimi: yüksüz hız 1,0 m/s, yükte yaklaşık 0,7 m/s; hedefin üstünde gerilim payı kalıyor.",
  ]);
}

// =====================================================================
// 3) Model
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("Model: iki denklem ve yansıyan yük", { placeholder: "title" });
  const denklemler = [
    ["Elektrik (Kirchhoff)", "L·di/dt + R·i = Va − K·ωm"],
    ["Mekanik (Newton), motor milinde", "Jeq·dωm/dt + beq·ωm = K·i − TL′"],
    ["Redüktör ve merdane", "v = (r/N)·ωm,   N = 6,25"],
  ];
  denklemler.forEach((d, i) => {
    const y = 1.5 + i * 1.5;
    kart(s, "denk_kart" + i, M, y, 7.3, 1.3);
    metin(s, "denk_etiket" + i, d[0], { x: M + 0.25, y: y + 0.15, w: 6.8, h: 0.3, fontSize: 14, color: HEX.muted });
    metin(s, "denk" + i, d[1], { x: M + 0.25, y: y + 0.5, w: 6.8, h: 0.65, fontFace: "Cambria", fontSize: 26, bold: false, color: HEX.navy, valign: "middle" });
  });
  stat(s, "st_jeq", 8.3, 1.5, 4.43, 1.45, "Jeq = 3,9·10⁻⁶", "kg·m²: yük ataleti N² = 39'a bölünüp motora yansır (Jeq'in %23'ü)", HEX.blue);
  stat(s, "st_tl", 8.3, 3.1, 4.43, 1.45, "TL′ = 2,8·10⁻³", "N·m: ürün düşünce motor milindeki yük torku (F = 0,78 N)", HEX.red);
  stat(s, "st_k", 8.3, 4.7, 4.43, 1.45, "K = 0,0175", "V·s/rad: tork ve zıt EMK sabiti (yüksüz 960 rpm, 0,1 A'dan)", HEX.teal);
  metin(s, "dipnot", "R = 10 Ω, η = 0,45, K katalogdan türetildi. L, Jm, bL ve μ kabul değerleridir.", { x: M, y: 6.35, w: 7.3, h: 0.6, fontSize: 13, color: HEX.muted });
  notlar(s, "A", "1,5 dk", [
    "Elektrik denklemindeki K·ωm zıt EMK: motorun doğal freni.",
    "Redüktör torku N ile çarpar, hızı böler; yük ataleti motora N² ile bölünerek yansır.",
    "Ürün düşünce sürtünme kuvveti F = μ·m·g = 0,78 N; motor milinde TL′ = F·r/(η·N).",
    "R ve K'yı durma akımından ve yüksüz değerlerden çıkardık; kalan sayılar kabul.",
  ]);
}

// =====================================================================
// 4) Transfer fonksiyonu
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("Açık çevrimde ürün düşünce hız %25 düşüyor", { placeholder: "title" });
  kart(s, "tf_kart", M, 1.45, 5.6, 2.45);
  metin(s, "tf_g", "G(s) = v/Va =\n(r/N)·K / [(Jeq·s + beq)(L·s + R) + K²]", { x: M + 0.25, y: 1.6, w: 5.15, h: 0.95, fontFace: "Cambria", fontSize: 18, color: HEX.navy, valign: "middle" });
  metin(s, "tf_gd", "Gd(s) = v/TL′ = −(r/N)(L·s + R) / [aynı payda]", { x: M + 0.25, y: 2.6, w: 5.15, h: 0.65, fontFace: "Cambria", fontSize: 18, color: HEX.navy, valign: "middle" });
  metin(s, "tf_kutup", "Kutuplar: −9,3 ve −3325 rad/s (mekanik ve elektrik)", { x: M + 0.25, y: 3.3, w: 5.15, h: 0.45, fontSize: 15, color: HEX.muted, valign: "middle" });
  stat(s, "st_tau", M, 4.1, 1.75, 1.6, "108 ms", "baskın zaman sabiti τ", HEX.blue);
  stat(s, "st_kdc", M + 1.9, 4.1, 1.75, 1.6, "0,078", "Kdc [(m/s)/V]", HEX.blue);
  stat(s, "st_u", M + 3.8, 4.1, 1.8, 1.6, "6,4 V", "0,5 m/s için gerilim", HEX.blue);
  metin(s, "tf_not", "Elektrik kutbu 0,3 ms ile çok hızlı: sistem yaklaşık birinci derece, G ≈ Kdc/(τs + 1).", { x: M, y: 5.95, w: 5.6, h: 0.8, fontSize: 14, color: HEX.muted });
  const f = fit(png("f_acik.png"), 6.3, 4.55);
  s.addImage({ path: png("f_acik.png"), x: 6.5 + (6.23 - f.w) / 2, y: 1.45, w: f.w, h: f.h, altText: "Açık çevrim hız cevabı: 6,4 V basamağı, t = 1 s'de ürün düşünce hız 0,376 m/s'ye iniyor", objectName: "grafik_acik" });
  metin(s, "grafik_acik_alt", "Açık çevrim: 6,4 V, ürün t = 1 s'de düşüyor", { x: 6.5, y: 1.45 + f.h + 0.1, w: 6.23, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  notlar(s, "B", "1 dk", [
    "Laplace dönüşümüyle iki transfer fonksiyonu: gerilimden hıza G, yük torkundan hıza Gd.",
    "İki kutup: hızlı olan elektrik, yavaş olan mekanik. τ = 108 ms.",
    "Açık çevrimde 6,4 V ile 0,5 m/s'ye çıkıyoruz; ürün düşünce hız 0,376 m/s'de kalıyor, kendini düzeltmiyor. Geri besleme bu yüzden gerekli.",
  ]);
}

// =====================================================================
// 5) P ve PI
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("P yetmez, PI kalıcı hatayı siler", { placeholder: "title" });
  const f = fit(png("f_p_pi.png"), 7.0, 4.7);
  s.addImage({ path: png("f_p_pi.png"), x: M, y: 1.5, w: f.w, h: f.h, altText: "Referans basamağı: P kontrol 0,30 m/s'de kalıyor, iki PI tasarımı 0,5 m/s'ye aşmasız oturuyor", objectName: "grafik_p_pi" });
  metin(s, "grafik_alt", "Referans basamağı 0,5 m/s", { x: M, y: 1.5 + f.h + 0.1, w: f.w, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  const x2 = 8.1, w2 = 4.63;
  stat(s, "st_p", x2, 1.5, w2, 1.5, "%39 kalıcı hata", "P kontrol, Kp = 20: hız 0,30 m/s'de kalır. Hata 1/(1 + Kp·Kdc)", HEX.gray);
  stat(s, "st_pi", x2, 3.15, w2, 1.5, "Kp = 19,8, Ki = 184", "PI, kutup sıfırlama (Ki/Kp = 1/τ). Aşma %0, ts = 0,27 s", HEX.blue);
  stat(s, "st_pi_kotu", x2, 4.8, w2, 1.5, "%7,2 düşüş", "Ama ürün düşünce hedef dışı: toparlanma 0,40 s (hedef ≤ 0,3 s)", HEX.red);
  notlar(s, "B", "1 dk", [
    "P kontrolde hata sıfır olursa gerilim de sıfır olur; bu yüzden her zaman bir hata kalır: Kp = 20 için %39.",
    "PI'da sıfırı yavaş kutba koyuyoruz (kutup sıfırlama); kapalı çevrim zaman sabiti τcl = τ/(Kp·Kdc) oluyor. τcl = 0,07 s seçince Kp = 19,8, Ki = 184.",
    "Basamak cevabı çok iyi ama yavaş kutup bozucu yolunda duruyor: ürün düşünce %7,2 düşüş, bu da hedefi kaçırıyor. Bunu I-P slaytında çözüyoruz.",
  ]);
}

// =====================================================================
// 6) Kararlılık
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("Kararlılık sınırından uzağız", { placeholder: "title" });
  const f1 = fit(png("f_rlocus.png"), 6.2, 3.4), f2 = fit(png("f_bode.png"), 5.6, 3.4);
  const gap = 0.45, total = f1.w + f2.w + gap, x0 = (SW - total) / 2;
  s.addImage({ path: png("f_rlocus.png"), x: x0, y: 1.4, w: f1.w, h: f1.h, altText: "Kök yer eğrisi, yakın plan: kutuplar reel eksende sola gidiyor", objectName: "grafik_rlocus" });
  s.addImage({ path: png("f_bode.png"), x: x0 + f1.w + gap, y: 1.4, w: f2.w, h: f2.h, altText: "Bode diyagramı: faz marjı 89,8 derece, kazanç marjı sonsuz", objectName: "grafik_bode" });
  metin(s, "alt1", "Kök yer eğrisi: Kp artarken kutuplar hep sol yarı düzlemde", { x: x0, y: 1.4 + f1.h + 0.08, w: f1.w, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  metin(s, "alt2", "Bode: PI ve motor, açık çevrim (faz −90° civarı)", { x: x0 + f1.w + gap, y: 1.4 + f2.h + 0.08, w: f2.w, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  const y = 5.4, h = 1.45, w = 3.9, gx = (SW - 2 * M - 3 * w) / 2;
  stat(s, "st_routh", M, y, w, h, "Routh", "a₃s³ + a₂s² + (a₁ + k·Kp)s + k·Ki = 0 için 0 < Ki < a₂(a₁ + k·Kp)/(a₃·k)", HEX.navy);
  stat(s, "st_ki", M + w + gx, y, w, h, "Ki < 109 000", "Kp = 19,8 için sınır. Tasarım Ki = 184: sınırın çok altında", HEX.blue);
  stat(s, "st_pm", M + 2 * (w + gx), y, w, h, "PM 89,8°", "GM sonsuz, geçiş frekansı 14,3 rad/s (hedef PM ≥ 45°)", HEX.green);
  notlar(s, "B", "1,5 dk", [
    "Karakteristik denklem üçüncü derece; Routh ilk sütunundan Kp > 0 ve Ki üst sınırı çıkıyor. Sınırın hemen altında en büyük kökün gerçek kısmı sıfıra çok yakın: formül doğru.",
    "Kök yer eğrisinde yavaş kutup ve PI sıfırı birbirini götürüyor; Kp arttıkça kutuplar sağ yarı düzleme geçmiyor.",
    "Bode: açık çevrim faz −90° civarında, faz marjı 89,8°. Bu marjlar doyma ve gecikme olmadan hesaplandı; gerçekçi hali Simulink'te.",
  ]);
}

// =====================================================================
// 7) I-P tasarımı
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("I-P düşüş hedefini sağlıyor, PI sağlamıyor", { placeholder: "title" });
  const hb = { bold: true, color: "FFFFFF", fill: { color: HEX.navy }, fontSize: 14, align: "center", valign: "middle" };
  const bd = [{ type: "none" }, { type: "none" }, { type: "solid", pt: 0.75, color: HEX.border }, { type: "none" }];
  const hucre = (t, extra) => ({ text: t, options: Object.assign({ fontSize: 15, align: "center", valign: "middle", border: bd, color: HEX.ink }, extra || {}) });
  const kotuR = { color: HEX.red, bold: true };
  const tablo = [
    ["Tasarım", "Kp", "Ki", "Aşma", "ts (%2)", "u en çok", "Düşüş", "Toparlanma"].map((t) => ({ text: t, options: hb })),
    [hucre("PI, τcl = 0,07 s", { align: "left" }), hucre("19,8"), hucre("184"), hucre("%0"), hucre("0,27 s"), hucre("9,9 V"), hucre("%7,2", kotuR), hucre("0,40 s", kotuR)],
    [hucre("PI, τcl = 0,05 s", { align: "left" }), hucre("27,8"), hucre("257"), hucre("%0"), hucre("0,19 s"), hucre("13,9 V (doyar)", kotuR), hucre("%5,9", kotuR), hucre("0,33 s", kotuR)],
    [hucre("I-P, ζ = 1, ωn = 25 rad/s", { align: "left", bold: true, fill: { color: "FDEBD9" } }), hucre("56,6", { fill: { color: "FDEBD9" } }), hucre("868", { fill: { color: "FDEBD9" } }), hucre("%0", { fill: { color: "FDEBD9" } }), hucre("0,23 s", { fill: { color: "FDEBD9" } }), hucre("8,7 V", { fill: { color: "FDEBD9" } }), hucre("%3,4", { fill: { color: "FDEBD9" }, bold: true, color: HEX.green }), hucre("0,14 s", { fill: { color: "FDEBD9" }, bold: true, color: HEX.green })],
  ];
  s.addTable(tablo, { x: M, y: 1.4, w: SW - 2 * M, colW: [3.3, 1.0, 1.0, 1.1, 1.3, 1.9, 1.2, 1.33], rowH: 0.46, fontFace: "Calibri", objectName: "tablo_karsilastirma" });
  const f = fit(png("f_ip_boz.png"), 6.5, 3.5);
  s.addImage({ path: png("f_ip_boz.png"), x: M, y: 3.55, w: f.w, h: f.h, altText: "Ürün düşünce hız: I-P 0,483 m/s'ye iniyor, PI tasarımları 0,464 ve 0,470'e iniyor", objectName: "grafik_ip_bozucu" });
  const x2 = 7.4, w2 = SW - M - x2;
  kart(s, "ip_kart", x2, 3.55, w2, 3.35);
  metin(s, "ip_formul", "u = (Ki/s)·(v* − v) − Kp·v", { x: x2 + 0.25, y: 3.7, w: w2 - 0.5, h: 0.55, fontFace: "Cambria", fontSize: 23, color: HEX.navy, valign: "middle" });
  s.addText([
    { text: "P kolu yalnız ölçülen hıza bakar: referans basamağında u sıçramaz", options: { bullet: true, breakLine: true } },
    { text: "Büyük Kp kullanılabilir, bozucu hızla bastırılır", options: { bullet: true, breakLine: true } },
    { text: "Kutup yerleştirme: Kp = (2ζωnτ − 1)/Kdc, Ki = ωn²τ/Kdc", options: { bullet: true } },
  ], { x: x2 + 0.25, y: 4.35, w: w2 - 0.5, h: 2.4, fontSize: 16, color: HEX.ink, fontFace: "Calibri", paraSpaceAfter: 8, valign: "top", margin: 0, isTextBox: true, objectName: "ip_maddeler" });
  notlar(s, "C", "1 dk", [
    "PI'da referans ve bozucu aynı kazançlara bağlı; büyük kazanç referansta 12 V'u aşıyor (τcl = 0,05 s için 13,9 V).",
    "I-P'de P kolu yalnız ölçüme bağlı, referansta u sıçramıyor. Bu yüzden Kp = 56,6 gibi büyük bir kazanç kullanabiliyoruz.",
    "Sonuç: düşüş %3,4, toparlanma 0,14 s, u en çok 8,7 V, aşma yok. Faz marjı 82°, kazanç marjı sonsuz.",
  ]);
}

// =====================================================================
// 8) Simulink
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("Simulink: doyma ve sürtünme sonucu bozmuyor", { placeholder: "title" });
  const f1 = fit(png("f_sim.png"), 6.0, 3.3), f2 = fit(png("f_aw.png"), 6.0, 3.3);
  s.addImage({ path: png("f_sim.png"), x: M, y: 1.4, w: f1.w, h: f1.h, altText: "Simulink: ürün t = 1 s'de düşünce I-P hızı PI'dan daha az düşüyor ve daha çabuk toparlanıyor", objectName: "grafik_sim" });
  s.addImage({ path: png("f_aw.png"), x: SW - M - f2.w, y: 1.4, w: f2.w, h: f2.h, altText: "Anti-windup testi: kapalıyken hız hedefi aşıyor, açıkken aşmadan oturuyor", objectName: "grafik_aw" });
  metin(s, "alt1", "Doyma 0–12 V ve Coulomb sürtünmesi açık, ürün t = 1 s", { x: M, y: 1.4 + f1.h + 0.08, w: f1.w, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  metin(s, "alt2", "Anti-windup, zorlama testi v* = 0,85 m/s", { x: SW - M - f2.w, y: 1.4 + f2.h + 0.08, w: f2.w, h: 0.3, fontSize: 12, color: HEX.muted, align: "center" });
  const y = 5.35, h = 1.5, w = 2.85, gx = (SW - 2 * M - 4 * w) / 3;
  stat(s, "st_s1", M, y, w, h, "%3,9 düşüş", "I-P, Simulink: ts 0,20 s, u en çok 9,8 V", HEX.orange);
  stat(s, "st_s2", M + (w + gx), y, w, h, "Ts = 20 ms", "Düşüş %4,6, u 11,2 V. Ts = 10 ms rahat", HEX.blue);
  stat(s, "st_s3", M + 2 * (w + gx), y, w, h, "%7,2 → %0", "Anti-windup ile aşma (kenetleme)", HEX.green);
  stat(s, "st_s4", M + 3 * (w + gx), y, w, h, "≈ 1,3 V", "Enkoder: u'da titreşim, düşüş %3,9 → %5,0", HEX.red);
  notlar(s, "C", "1 dk", [
    "Simulink modelinde doyma (0–12 V), Coulomb sürtünmesi, ayrık kontrolcü ve enkoder kuantalaması var. Doğrusal analizle uyumlu: I-P düşüşü %3,9, PI %7,6.",
    "Anti-windup kenetleme ile toplam u üzerinde. Normal referansta fark yok; v* = 0,85 m/s zorlama testinde kapalıyken aşma %7,2, açıkken %0. (0,85 m/s ürün varken 12 V ile tutulamaz: bu fiziksel sınır.)",
    "Enkoderde bir sayım 0,023 m/s; Kp ile çarpılınca u'da yaklaşık 1,3 V titreşim. Hareketli ortalama titreşimi azaltıyor ama gecikme ekleyip düşüşü %5,0'dan %7,0'a çıkarıyor, o yüzden kullanmadık.",
  ]);
}

// =====================================================================
// 9) Sonuç
// =====================================================================
{
  const s = pres.addSlide({ masterName: "ACIK" });
  s.addText("Sonuç: hedefler sağlandı, sınır 0,29 kg", { placeholder: "title" });
  const hb = { bold: true, color: "FFFFFF", fill: { color: HEX.navy }, fontSize: 14, align: "center", valign: "middle" };
  const bd = [{ type: "none" }, { type: "none" }, { type: "solid", pt: 0.75, color: HEX.border }, { type: "none" }];
  const h = (t, extra) => ({ text: t, options: Object.assign({ fontSize: 14, align: "center", valign: "middle", border: bd, color: HEX.ink }, extra || {}) });
  const g = { color: HEX.green, bold: true }, r_ = { color: HEX.red, bold: true };
  const tablo = [
    ["Hedef", "PI", "I-P"].map((t) => ({ text: t, options: hb })),
    [h("Aşma ≤ %5", { align: "left" }), h("✔ %0", g), h("✔ %0", g)],
    [h("ts (%2) ≤ 0,5 s", { align: "left" }), h("✔ 0,27 s", g), h("✔ 0,23 s", g)],
    [h("Kalıcı hata 0", { align: "left" }), h("✔", g), h("✔", g)],
    [h("Düşüş ≤ %5", { align: "left" }), h("✘ %7,2", r_), h("✔ %3,4 (Simulink %3,9)", g)],
    [h("Toparlanma ≤ 0,3 s", { align: "left" }), h("✘ 0,40 s", r_), h("✔ 0,14 s", g)],
    [h("u 0–12 V", { align: "left" }), h("✔ 9,9 V", g), h("✔ 8,7 V", g)],
    [h("PM ≥ 45°", { align: "left" }), h("✔ 89,8°", g), h("✔ 81,7°", g)],
  ];
  s.addTable(tablo, { x: M, y: 1.4, w: 6.4, colW: [2.3, 1.5, 2.6], rowH: 0.45, fontFace: "Calibri", objectName: "tablo_hedefler" });

  const kutle = veri.kutle.map((v) => String(v).replace(".", ","));
  const cvs = [
    { name: "I-P, R = 8 Ω", labels: kutle, values: veri.t1_R8 },
    { name: "I-P, R = 10 Ω", labels: kutle, values: veri.t1_R10 },
    { name: "I-P, R = 12 Ω", labels: kutle, values: veri.t1_R12 },
    { name: "PI, R = 10 Ω", labels: kutle, values: veri.t2_R10 },
    { name: "Hedef %5", labels: kutle, values: veri.kutle.map(() => 5) },
  ];
  s.addChart(pres.charts.LINE, cvs, {
    x: 7.25, y: 1.3, w: 5.5, h: 3.85, objectName: "grafik_kutle",
    chartColors: ["F2B27A", HEX.orange, "B5651D", HEX.blue, HEX.red],
    lineSize: 3, lineDataSymbol: "none", lineDash: "solid",
    showTitle: true, title: "Ürün düşünce hız düşüşü [%]", titleFontSize: 16, titleColor: HEX.ink, titleFontFace: "+mn-lt",
    showLegend: true, legendPos: "b", legendFontSize: 13, legendFontFace: "+mn-lt", legendColor: HEX.muted,
    catAxisTitle: "Ürün kütlesi [kg]", showCatAxisTitle: true, catAxisTitleFontSize: 13, catAxisTitleColor: HEX.muted, catAxisTitleFontFace: "+mn-lt",
    catAxisLabelColor: HEX.muted, catAxisLabelFontSize: 13, catAxisLabelFontFace: "+mn-lt",
    valAxisLabelColor: HEX.muted, valAxisLabelFontSize: 13, valAxisLabelFontFace: "+mn-lt", valAxisMaxVal: 20, valAxisMinVal: 0, valAxisMajorUnit: 5,
    valGridLine: { color: HEX.border, size: 0.75 }, catGridLine: { style: "none" },
  });
  kart(s, "sinir_kart", M, 5.3, 6.4, 1.45);
  metin(s, "sinir_baslik", "Sınırlar", { x: M + 0.25, y: 5.4, w: 5.9, h: 0.35, fontFace: "Cambria", fontSize: 18, bold: true, color: HEX.navy });
  metin(s, "sinir_metin", "Tasarım 0,2 kg ürün için yapıldı. Düşüş hedefi R = 10 Ω'da 0,29 kg'a, R = 12 Ω'da 0,25 kg'a kadar sağlanıyor. Enkoderle düşüş %5,0 (sınırda). Sayılar katalog ve kabul değeri.", { x: M + 0.25, y: 5.8, w: 5.9, h: 1.05, fontSize: 15, color: HEX.ink });
  kart(s, "sonraki_kart", 7.25, 5.3, SW - M - 7.25, 1.45);
  metin(s, "sonraki_baslik", "Sonraki adım: donanım", { x: 7.5, y: 5.4, w: 5.0, h: 0.35, fontFace: "Cambria", fontSize: 18, bold: true, color: HEX.navy });
  metin(s, "sonraki_metin", "TB6612FNG sürücü, ESP32 veya STM32, 10 ms döngü. Önce R, K ve τ ölçülüp modelle karşılaştırılır.", { x: 7.5, y: 5.8, w: 5.0, h: 1.05, fontSize: 15, color: HEX.ink });
  notlar(s, "C", "1 dk", [
    "Hedeflerin tamamı I-P ile sağlandı; PI düşüş ve toparlanmada hedefin dışında kaldı.",
    "Ürün kütlesi arttıkça bozucu torku orantılı büyüyor: I-P düşüş hedefini R = 10 Ω'da 0,29 kg'a kadar sağlıyor, R = 12 Ω'da 0,25 kg'a kadar. Daha ağır ürün için kazançlar yeniden ayarlanmalı.",
    "Bütün sayılar katalog değeri veya kabul; sonraki adım donanımda R, K ve τ'yu ölçüp modeli doğrulamak.",
    "Soru payı için ayrıca süre ayırın.",
  ]);
}

(async () => {
  const out = path.join(__dirname, "konveyor_sunum.pptx");
  await pres.writeFile({ fileName: out });
  if (applyTheme) await applyTheme(out, THEME);
  console.log("yazıldı:", out);
})();
