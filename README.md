# 🏝️ LokaTrip — UAS Mobile Programming Practicum

> **LokaTrip** adalah aplikasi mobile berbasis Flutter untuk panduan, rekomendasi, dan manajemen rencana perjalanan wisata lokal Indonesia yang dilengkapi dengan pelacakan lokasi GPS dinamis, prakiraan cuaca lokal terintegrasi, notifikasi sistem interaktif, dan penjadwalan itinerary perjalanan terpadu.

Aplikasi ini merupakan pengembangan lanjutan dari proyek UTS sesuai ketentuan UAS Mobile Programming Practicum 2026/2027.

---

## 🌟 Fitur Baru & Peningkatan (UTS ke UAS)

| No | Fitur / Komponen | Deskripsi di UTS | Pembaruan di UAS |
|---|---|---|---|
| 1 | **Jumlah Halaman Utama** | 3 Halaman (*Beranda, Eksplorasi, Tersimpan*) | **5 Tab Navigasi** (*Beranda, Eksplorasi, Jadwal, Riwayat, Tersimpan*) + halaman Detail |
| 2 | **Lokasi & Jarak Pengguna** | Statis / Belum ada perhitungan jarak | **Dinamis Realtime (Haversine Formula)** dengan pilihan multi-koordinat kota & estimasi jarak akurat |
| 3 | **Prakiraan Cuaca Lokal** | Belum ada fitur informasi cuaca | **Cuaca real-time Open-Meteo API** per koordinat destinasi, lengkap ikon, suhu, dan tips |
| 4 | **Pusat Notifikasi Interaktif** | Lonceng statis | **Sistem Notifikasi Lengkap (Bottom Sheet)** untuk info cuaca, pengingat jadwal, dan pembaruan lokasi |
| 5 | **Manajemen Rencana Wisata (Itinerary)** | Belum ada | **Halaman Rencana Wisata Interaktif**: date/time picker, estimasi biaya, catatan, dan checklist |
| 6 | **Integrasi Aksi Detail** | Tombol aksi statis | **Tombol "Booking" & "Jadwal"** dengan modal terintegrasi ke Rencana Wisata |
| 7 | **Ulasan Destinasi** | Belum ada | **Section ulasan** dengan rating, ulasan komunitas via REST API, dan form ulasan pengguna |
| 8 | **Booking Rombongan** | Belum ada | **Pilih jumlah personil**, diskon otomatis (5%/10%), dan perbandingan harga kompetitor |
| 9 | **Riwayat Kunjungan** | Belum ada | **Tab Riwayat**: harga saat kunjungan vs harga sekarang (naik/turun %) + aksi "Booking Lagi" |
| 10 | **Navigasi ke Peta** | Belum ada | Tombol **Google Maps** membuka koordinat destinasi lewat `url_launcher` |
| 11 | **Autentikasi & Profil** | Belum ada | **Register, login, auto-login session**, dan **menu profil** (edit profil, booking saya, destinasi tersimpan, bantuan, tentang, keluar) |
| 12 | **Lokasi GPS Real-time** | Pilih manual dari daftar kota | **Koordinat asli perangkat via `geolocator`**, nama kota dari **API reverse geocoding BigDataCloud**, dengan fallback pilih manual |
| 13 | **Kategori Wahana** | Hanya Alam, Pantai, Budaya, Kuliner | **Kategori ke-5 "Wahana"**: Jatim Park 3, Dufan, dan Waterbom Bali (filter Eksplorasi + tile kategori Beranda) |
| 14 | **Jumlah Destinasi** | 4 destinasi | **17 destinasi** dengan **minimal 2 per kategori** (Alam: Bromo, Danau Toba, Kawah Ijen; Pantai: Raja Ampat, Kelingking, Pink Beach; Budaya: Penglipuran, Borobudur, Tana Toraja; Kuliner: Gudeg, Pempek, Sate Padang; Wahana: Jatim Park 3, Dufan, Waterbom, Trans Studio, Bali Safari) |

---

## 🏗️ Arsitektur Proyek Modular

```text
lib/
├── main.dart                          # Entry point aplikasi
├── app/
│   └── lokatrip_app.dart              # MaterialApp, tema & auth gate (Login ↔ MainShell)
├── models/
│   ├── destination.dart               # Destinasi + koordinat, cuaca, harga & harga kompetitor
│   ├── weather.dart                   # Data cuaca + pemetaan kode WMO Open-Meteo
│   ├── review.dart                    # Model ulasan (API & lokal)
│   ├── booking.dart                   # Model booking (pax, diskon, total)
│   ├── visit_record.dart              # Riwayat kunjungan & harga saat itu
│   ├── itinerary.dart                 # Model jadwal perjalanan
│   ├── notification_item.dart         # Model notifikasi
│   ├── user.dart                      # Akun lokal (hash password + salt)
│   └── user_location.dart             # Lokasi GPS & formula Haversine
├── data/
│   └── destinations.dart              # Dataset 17 destinasi, minimal 2 per kategori (Alam, Pantai, Budaya, Kuliner, Wahana)
├── services/
│   ├── weather_service.dart           # Klien Open-Meteo API + cache & fallback
│   ├── review_service.dart            # Klien ulasan REST API + fallback lokal
│   ├── storage_service.dart           # Persistensi booking, riwayat & ulasan
│   ├── auth_service.dart              # Register, login, logout, session & edit profil
│   ├── location_service.dart          # GPS real-time + reverse geocoding nama kota
│   └── pricing_service.dart           # Diskon rombongan & perbandingan harga
├── utils/
│   └── formatters.dart                # Format Rupiah, tanggal & persentase
├── screens/
│   ├── main_shell.dart                # Shell 5 tab & state terpusat
│   ├── home_page.dart                 # Beranda, status GPS, notifikasi
│   ├── explore_page.dart              # Pencarian & filter kategori
│   ├── itinerary_page.dart            # Rencana Wisata
│   ├── history_page.dart              # Riwayat kunjungan & booking
│   ├── saved_page.dart                # Destinasi tersimpan
│   ├── detail_page.dart               # Detail, cuaca live, ulasan, Maps & booking
│   ├── login_page.dart                # Form masuk + akun demo
│   ├── register_page.dart             # Form daftar akun
│   └── profile_page.dart              # Profil, menu, edit profil & keluar
└── widgets/
    ├── auth_fields.dart               # Kolom input & banner error form auth
    ├── category_tile.dart             # Tile kategori
    ├── destination_card.dart          # Kartu destinasi (cuaca & jarak dinamis)
    ├── location_picker_dialog.dart    # Pemilih lokasi
    ├── notifications_sheet.dart       # Pusat notifikasi
    ├── booking_sheet.dart             # Form booking pax, diskon & kompetitor
    └── reviews_section.dart           # Daftar & form ulasan
```

---

## 🔌 Integrasi API

| API | Endpoint | Kegunaan |
|---|---|---|
| Open-Meteo Forecast | `api.open-meteo.com/v1/forecast` | Cuaca real-time tiap destinasi (tanpa API key) |
| DummyJSON Comments | `dummyjson.com/comments` | Ulasan komunitas (mock REST, tanpa API key) |
| Google Maps URL | `google.com/maps/search/?api=1&query=lat,lng` | Membuka lokasi destinasi di aplikasi Maps |
| BigDataCloud Reverse Geocode | `api.bigdatacloud.net/data/reverse-geocode-client` | Mengubah koordinat GPS menjadi nama kota (tanpa API key) |

Semua request punya timeout dan **fallback lokal**, sehingga aplikasi tetap berjalan
saat perangkat offline (badge akan menunjukkan "Data cadangan lokal").
Harga kompetitor pada fitur perbandingan merupakan **data sampel**.

### Penyimpanan lokal (`shared_preferences`)

| Key | Isi |
|---|---|
| `lokatrip_users` | Daftar akun (hash password + salt) |
| `lokatrip_session` | Id pengguna yang sedang login |
| `lokatrip_bookings` | Booking rombongan (tanggal, jumlah orang, diskon, total) |
| `lokatrip_itineraries` | Agenda Rencana Wisata, termasuk agenda dari booking |
| `lokatrip_visits` | Riwayat kunjungan untuk perbandingan harga |
| `lokatrip_local_reviews` | Ulasan yang ditulis dari aplikasi |

Agenda disimpan setiap kali ditambah, dicentang selesai, atau dihapus, sehingga
jadwal tidak hilang setelah aplikasi ditutup.

---

## 🔐 Autentikasi & Profil

Fitur ini mengikuti masukan aslab: **register, login, dan menu profil**.

- **Akun lokal**: disimpan di `shared_preferences` (tanpa backend/Firebase).
- **Keamanan**: password di-hash **SHA-256 + salt acak** memakai paket `crypto`,
  jadi password asli tidak pernah disimpan.
- **Auto-login**: session disimpan di key `lokatrip_session` dan dibaca saat app dibuka.
- **Akun demo**: `demo@lokatrip.id` / `123456` (dibuat otomatis saat pertama dijalankan).
- **Profil** dibuka dari avatar di Beranda, berisi Edit Profil, Booking Saya,
  Destinasi Tersimpan, Bantuan, Tentang Aplikasi, dan Keluar.
- **Validasi**: nama minimal 3 karakter, format email, password minimal 6 karakter,
  konfirmasi password harus sama, dan email tidak boleh duplikat.

> Catatan: autentikasi ini lokal per perangkat, bukan autentikasi produksi.
> Data booking/riwayat masih tersimpan global di perangkat, belum dipisah per akun.

---

## 📍 Lokasi GPS Real-time

Sesuai masukan aslab, posisi pengguna tidak lagi hanya dipilih manual:

- **Koordinat** diambil dari GPS perangkat lewat paket `geolocator`
  (izin `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`).
- **Nama kota** diambil dari **API BigDataCloud** (reverse geocoding, tanpa API key)
  dan tetap berfungsi di Flutter Web.
- Bila GPS/izin/API gagal, aplikasi otomatis kembali ke **pilihan manual 5 kota**.
- Setelah izin pernah diberikan, lokasi disinkronkan otomatis saat aplikasi dibuka.
- Jarak semua destinasi (Haversine) langsung dihitung ulang dari koordinat baru.

Untuk demo di emulator, atur koordinat simulasi (urutan: **longitude latitude**):

```bash
adb emu geo fix 112.6145 -7.9525
```

---

## 📱 Panduan Menjalankan Aplikasi

Pastikan Flutter SDK (^3.13 / ^3.14) sudah terpasang.

1. **Unduh dependensi**:
   ```bash
   flutter pub get
   ```

2. **Jalankan analisis kode & pengujian otomatis**:
   ```bash
   flutter analyze
   flutter test
   ```

   Saat ini tersedia **56 pengujian otomatis** (unit + widget) yang mencakup
   pemetaan kode cuaca WMO, parsing respons API, perhitungan diskon & harga
   kompetitor, serialisasi model, navigasi 5 tab, alur register/login/profil,
   serta parsing lokasi GPS.

3. **Jalankan di emulator/device**:
   ```bash
   flutter run
   ```

4. **Jalankan di Google Chrome (Web)**:
   ```bash
   flutter run -d chrome
   ```

---

## 📷 Sumber Foto Destinasi

Semua foto di `assets/images/` diunduh dari Wikimedia Commons (lisensi bebas, wajib mencantumkan kredit):

| Destinasi | File lokal | Sumber | Lisensi |
|---|---|---|---|
| Bromo (kartu) | `bromo.jpg` | [Mount Bromo at sunrise, showing its volcanoes and Mount Semeru](https://commons.wikimedia.org/wiki/File:Mount_Bromo_at_sunrise,_showing_its_volcanoes_and_Mount_Semeru_(background).jpg) oleh Thomas Hirsch | CC BY-SA 3.0 |
| Bromo (banner Beranda) | `hero_bromo.jpg` | [Gunung Bromo sunrise - Indonesia](https://commons.wikimedia.org/wiki/File:Gunung_Bromo_sunrise_-_Indonesia.jpg) oleh Thomas Fuhrmann | CC BY-SA 4.0 |
| Raja Ampat | `raja_ampat.jpg` | [Piaynemo Island, Raja Ampat](https://commons.wikimedia.org/wiki/File:Piaynemo_Island,_Raja_Ampat,_West_Papua,_Indonesia.jpg) oleh Irma Ade | CC BY-SA 4.0 |
| Penglipuran | `penglipuran.jpg` | [ID-bali-penglipuran-2](https://commons.wikimedia.org/wiki/File:ID-bali-penglipuran-2.jpg) oleh Balou46 | CC BY-SA 4.0 |
| Gudeg Yu Djum | `gudeg.jpg` | [Gudeg Sagan Yogyakarta](https://commons.wikimedia.org/wiki/File:Gudeg_Sagan_Yogyakarta.jpg) oleh Pinerineks | CC BY-SA 4.0 |
| Jatim Park 3 | `wahana_jatimpark3.jpg` | [Gerbang Jatim Park 3 Carnival](https://commons.wikimedia.org/wiki/File:Gerbang_Jatim_Park_3_Carnival.jpg) oleh Ulumarifah | CC BY-SA 4.0 |
| Dufan | `wahana_dufan.jpg` | [Rumah Misteri Dufan](https://commons.wikimedia.org/wiki/File:Rumah_Misteri_Dufan_20250503_151837.jpg) oleh Naval Scene | CC BY-SA 4.0 |
| Waterbom Bali | `wahana_waterbom.jpg` | [Waterbom Park Lazy River](https://commons.wikimedia.org/wiki/File:WaterbomParkLazyRiver.jpg) oleh Scoreed | CC BY 2.5 |
| Danau Toba | `danau_toba.jpg` | Aset awal proyek (sumber tidak tercatat) | - |
| Kawah Ijen | `kawah_ijen.jpg` | [Ijen Crater](https://commons.wikimedia.org/wiki/File:Ijen_Creater.jpg) oleh Ivuvisual | CC BY-SA 4.0 |
| Kelingking | `kelingking.jpg` | [Kelingking Beach (T-Rex Bay) img 09](https://commons.wikimedia.org/wiki/File:Kelingking_Beach_(T-Rex_Bay)_of_Nusa_Penida,_Bali_(2025)_-_img_09.jpg) oleh Chainwit. | CC BY 4.0 |
| Pink Beach | `pink_beach.jpg` | [Pink Beach, Komodo, 2016 (03)](https://commons.wikimedia.org/wiki/File:Pink_Beach,_Komodo,_2016_(03).jpg) oleh Bahnfrend | CC BY-SA 4.0 |
| Borobudur | `borobudur.jpg` | [Borobudur Sunrise and Volcano View](https://commons.wikimedia.org/wiki/File:Borobudur_Sunrise_and_Volcano_View.jpg) oleh Christopher Michel | CC BY-SA 4.0 |
| Tana Toraja | `tana_toraja.jpg` | [Tana Toraja, Kete Kesu, tongkonan](https://commons.wikimedia.org/wiki/File:Tana_Toraja,_Kete_Kesu,_tongkonan_(6823189476).jpg) oleh Arian Zwegers | CC BY 2.0 |
| Pempek | `pempek.jpg` | [Pempek Palembang](https://commons.wikimedia.org/wiki/File:Pempek_palembang.jpg) oleh Arvinefriani | CC BY 4.0 |
| Sate Padang | `sate_padang.jpg` | [Sate Padang](https://commons.wikimedia.org/wiki/File:Sate_padang.jpg) oleh Sabjan Badio | CC BY-SA 4.0 |
| Trans Studio | `trans_studio.jpg` | [Trans Studio Bandung](https://commons.wikimedia.org/wiki/File:Transtudio_bandung_-_panoramio.jpg) oleh gunawan ione | CC BY 3.0 |
| Bali Safari | `bali_safari.jpg` | [Bali Safari & Marine Park](https://commons.wikimedia.org/wiki/File:Bali_Safari_%26_Marine_Park.jpg) oleh Walter Lim | CC BY 2.0 |

---

## 👨‍💻 Identitas Mahasiswa

- **Nama**: Ghazy Praba Aryasatya
- **NIM**: 240605110099
- **Mata Kuliah**: Mobile Programming Practicum
- **Dosen Pengampu**: Khadijah Fahmi Hayati Holle, S.Kom., M.Kom
- **Program Studi**: Teknik Informatika, UIN Maulana Malik Ibrahim Malang
