# Sholatyuknak 🕌

[![Build](https://github.com/blackfalseto/sholatku-anak/actions/workflows/build.yml/badge.svg)](https://github.com/blackfalseto/sholatku-anak/actions/workflows/build.yml)

Aplikasi jadwal sholat dan puasa interaktif untuk anak-anak, dibuat dengan
Flutter (Android & iOS). Desain ramah anak, bahasa Indonesia, tanpa iklan,
tanpa akun, semua data tersimpan di perangkat.

## Unduh

Rilis terkompilasi ada di [halaman Releases](https://github.com/blackfalseto/sholatku-anak/releases)
dan juga dibangun otomatis di tab **Actions** (artefak `sholatyuknak-apk` dan
`sholatyuknak-ios-ipa`).

- **Android**: pasang APK langsung.
- **iOS**: IPA tanpa tanda tangan. Untuk iPhone tanpa jailbreak, tandatangani
  dulu dengan sertifikatmu (AltStore/SideStore/Xcode). Di perangkat dengan
  TrollStore/TrollStore Lite, IPA bisa langsung dipasang.

## Fitur

- **Jadwal sholat akurat** perhitungan astronomis (algoritma PrayTimes),
  metode Kemenag RI, MWL, Umm al-Qura, atau Egypt. 38 kota Indonesia + pencarian.
- **Kartu sholat berikutnya** dengan hitung mundur langsung dan progres waktu.
- **Centang sholat** 5 waktu, animasi bintang, getaran halus.
- **Puasa**: Ramadan (terdeteksi dari kalender hijriah Umm al-Qura),
  Senin/Kamis, Ayyamul Bidh (13-15), daftar puasa sunnah terdekat.
- **Bintang & lencana**: 1 bintang per sholat, bonus 2 untuk 5 waktu lengkap,
  bonus 3 untuk puasa; level dan 6 lencana capaian.
- **Pengaturan**: nama, kota, metode, koreksi tanggal hijriah ±2 hari,
  hapus semua catatan.
- Tips harian dengan sumber hadits masyhur.

## Struktur

```
lib/
  core/       perhitungan murni: waktu sholat, hijriah, puasa, kota, tema
  data/       model dan state (SharedPreferences)
  ui/         halaman dan widget
  main.dart   entry point
test/         unit test + widget test
tool/         skrip platform untuk CI
```

Folder `android/` dan `ios/` tidak di-commit. Saat build, CI menjalankan
`flutter create` lalu `tool/patch_platforms.py` menyetel nama aplikasi.

## Build

```bash
flutter pub get
bash tool/bootstrap_platforms.sh   # sekali, untuk buat android/ + ios/
dart run flutter_launcher_icons    # sekali
flutter analyze
flutter test
flutter build apk --release
flutter build ios --release --no-codesign
```

GitHub Actions (`build.yml`) otomatis membuat APK release dan IPA iOS tanpa
tanda tangan (`Payload/Runner.app`) di tab **Actions**.

## Catatan teknis

- Waktu sholat dihitung dari koordinat kota; bisa berbeda 1-2 menit dari
  jadwal masjid setempat.
- Tanggal hijriah memakai kalender Umm al-Qura (paket `hijri`) dan bisa
  dikoreksi ±2 hari di pengaturan untuk menyesuaikan keputusan pemerintah.
- Aplikasi ini tidak memakai izin apa pun (tanpa lokasi, tanpa internet).
- `flutter build ios --no-codesign` di runner CI tetap menuntut Development
  Team di akhir proses; workflow memeriksa `Runner.app` yang sudah terbentuk
  dan melanjutkannya.
