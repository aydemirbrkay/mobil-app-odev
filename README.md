# Bilimsel Hesap Makinesi (Flutter & Dart)

**4638 — Mobile Application Development** dersi kapsamında verilen
"Scientific Calculator UI & Business with Dart & Flutter" ödevi için
Flutter ve Dart ile geliştirilmiş bir bilimsel hesap makinesi
uygulamasıdır.

## Özellikler

- Üst kısımda **Scientific Calculator** başlığını ve büyük sonucu gösteren
  siyah ekran.
- Bilimsel fonksiyonlar: `sin(`, `cos(`, `tan(`, `log(` (10 tabanı),
  `sqrt(`, `^` (üs alma) ve parantezler.
- Standart aritmetik işlemler: `+`, `-`, `×`, `÷`.
- 0 – 9 rakam tuşları ve ondalık nokta.
- Geri silme tuşu (tek karakter siler), `C` (tüm ekranı temizler) ve `=`
  (ifadeyi hesaplar).
- Trigonometrik fonksiyonlar girdiyi **derece** olarak değerlendirir
  (örnek: `sin(30) = 0.5`).

## Kullanılan Teknolojiler

- Flutter 3.41 / Dart 3.11
- [`math_expressions`](https://pub.dev/packages/math_expressions) — Kullanıcının
  girdiği matematiksel ifadenin parse edilmesi ve hesaplanması için.

## Kurulum ve Çalıştırma

Projeyi klonladıktan sonra bağımlılıkları yükleyin:

```bash
flutter pub get
```

Ardından platforma göre çalıştırın:

```bash
flutter run -d chrome     # Web tarayıcısında
flutter run -d edge       # Edge tarayıcısında
flutter run               # Bağlı bir Android cihazda / emülatörde
flutter run -d windows    # Windows masaüstü (Visual Studio C++ workload gerekir)
```

VS Code kullanıyorsanız `Run and Debug` panelinden **Flutter (Chrome)**
yapılandırmasını seçip **F5** ile de başlatabilirsiniz.

## Test ve Statik Analiz

```bash
flutter analyze
flutter test
```

Hazır widget testleri başlangıç durumunu, temel aritmetiği, derece
modundaki trigonometriyi, karekök + üs alma ve `C` tuşunu doğrular.

## Proje Yapısı

```
lib/
  main.dart            # Uygulama, hesap makinesi ekranı, ifade hesaplama
test/
  widget_test.dart     # Arayüz ve hesaplama mantığı için widget testleri
.vscode/
  launch.json          # VS Code çalıştırma yapılandırmaları (Chrome, Edge, vb.)
```

## Çalışma Mantığı (Kısaca)

1. Kullanıcı tuşlara bastıkça ifade dize olarak biriktirilir
   (örn. `sin(30)+sqrt(9)`).
2. `=` tuşuna basıldığında:
   - `×` → `*`, `÷` → `/` dönüşümü yapılır.
   - `sin/cos/tan(...)` argümanları otomatik olarak `* pi / 180` ile
     çarpılarak dereceden radyana çevrilir.
   - İfade `math_expressions` ile parse edilip değerlendirilir.
   - Sonuç sayısal olarak biçimlendirilip ekrana yazılır.
3. `C` ekranı tamamen sıfırlar, geri silme tuşu son karakteri kaldırır.
