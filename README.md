# Temukan Barangmu

## Deskripsi
Temukan Barangmu adalah aplikasi prototype untuk membantu mahasiswa melaporkan
barang hilang di kampus dan melihat barang yang sudah ditemukan.

## Identitas Aplikasi
- **Nama:** Temukan Barangmu
- **Tema:** Lost & Found kampus
- **Tujuan:** Mempermudah pelaporan dan pencarian barang hilang/ditemukan di lingkungan kampus.
- **Pengguna sasaran:** Mahasiswa, dosen, dan staf kampus.

## Milestone Saat Ini
API/Data Extension v1.1 (BAB 8) di atas Mini App v1.0 (integrasi Prototype v0.0, UI Blueprint, Navigation v0.1, Form & Validation v0.2, Data Module v0.3)

## Versi
v1.1 - API/Data Extension (sebelumnya v1.0 - Mini App Release)

## Fitur Minimal Mini App v1.0
| No | Fitur | Implementasi |
|---|---|---|
| 1 | Identitas aplikasi | Bagian "Identitas Aplikasi" di atas + Welcome screen |
| 2 | UI dasar | Tema konsisten (`theme.dart`), kartu, ikon + label, kontras teks |
| 3 | Minimal 3 screen | Welcome, Login, Registrasi, Home, Profil, Lapor, Daftar Barang |
| 4 | Navigasi | Named routes di `main.dart` |
| 5 | Form + validasi | Login, Registrasi, Profil, Lapor (`utils/validators.dart`) |
| 6 | User feedback | SnackBar, dialog konfirmasi, teks status |
| 7 | Data lokal/mock | `List<LostItem>` + 3 data contoh |
| 8 | CRUD sederhana | Create, Read, Update, Delete (4 dari 4) |
| 9 | Empty state | Daftar Barang dan Home |
| 10 | Dokumentasi | README.md, CHANGELOG.md (sampai v1.0), AI_USAGE.md |
| 11 | Bukti running | `flutter run -d chrome` + screenshot/video: [isi link] |

## Daftar Screen
- Welcome
- Login
- Registrasi
- Home (statistik + laporan terbaru)
- Profil Saya (Form Data Pengguna, BAB 6)
- Form Lapor Barang (juga dipakai sebagai form Ubah Laporan)
- Daftar Barang / Data Module (cari, filter, ubah, hapus, tandai ditemukan)
- Info Kampus (BAB 8: data dari REST API atau local JSON)

## Cara Menjalankan
```bash
flutter pub get
flutter run -d chrome
```

---

## BAB 6 - Form & Validation v0.2

### Fitur
- Form dengan `Form`, `GlobalKey<FormState>`, dan `TextFormField` + `validator`.
- Form: Login, Registrasi, Profil Saya, Lapor Barang.
- Aturan validasi dipusatkan di `lib/utils/validators.dart`.
- Pesan error yang jelas di bawah input.
- User feedback: `SnackBar` dan teks status (`StatusText`, state via `setState`).
- `TextEditingController` selalu di-`dispose()`; `mounted` dicek sebelum memakai `context` setelah proses.
- Navigasi v0.1 tetap berjalan.

### Aturan Validasi
| Input | Aturan | Pesan error |
|---|---|---|
| Nama / Nama barang / Lokasi | Wajib, minimal 3 karakter | "... tidak boleh kosong" / "... minimal 3 karakter" |
| Email | Wajib, format `x@y.z` | "Email tidak boleh kosong" / "Format email belum sesuai" |
| Password | Wajib, minimal 6 karakter | "Password tidak boleh kosong" / "Password minimal 6 karakter" |
| Konfirmasi password | Wajib, sama dengan password | "Password tidak sama" |
| Ciri-ciri barang | Wajib, minimal 10 karakter | "Ciri-ciri minimal 10 karakter" |
| Kontak | Wajib, 8-15 angka | "Nomor kontak harus 8-15 angka" |

### Skenario Uji BAB 6
| Skenario | Input | Hasil yang diharapkan |
|---|---|---|
| Form kosong | Semua kosong, tekan submit | Pesan error di tiap input + status "Periksa kembali input yang belum valid" |
| Nama terlalu pendek | Nama: `An` | "Nama minimal 3 karakter" |
| Email tidak valid | `tanpa-at` | "Format email belum sesuai" |
| Form valid | Nama & email benar (Profil) | SnackBar "Data berhasil diproses" + teks status berubah |
| Navigasi tetap berjalan | Home -> Profil -> kembali | Tanpa error |

---

## BAB 7 - Data Module v0.3

### Model Data
`LostItem` (`lib/models/lost_item.dart`): id, name, category, location, date, description, contact, found.

### Sumber Data
Data sementara di memori aplikasi menggunakan `List<LostItem>` dan mock data
(3 data awal di `lib/services/item_service.dart`). Data hilang saat aplikasi di-restart.
Input create/update memakai form tervalidasi dari BAB 6.

### Fitur
- **Create**: tambah laporan lewat form Lapor.
- **Read**: daftar, pencarian, filter Semua/Hilang/Ditemukan.
- **Update**: tombol "Ubah" membuka form yang sama (terisi data lama); "Tandai ditemukan".
- **Delete**: tombol "Hapus" dengan dialog konfirmasi.
- Empty state di Daftar Barang dan Home.
- SnackBar setelah tambah, ubah, hapus, dan tandai ditemukan.
- Navigasi v0.1 dan Form & Validation v0.2 tetap berjalan.

### Skenario Uji BAB 7
| Skenario | Aksi | Hasil yang diharapkan |
|---|---|---|
| Read data awal | Buka Daftar Barang | 3 data awal tampil |
| Create | Lapor Barang, isi form valid, kirim | Data baru di atas + SnackBar "Data berhasil ditambahkan" |
| Update | "Ubah", ganti nilai, simpan | Data berubah + SnackBar "Data berhasil diperbarui" |
| Delete | "Hapus" lalu "Hapus" di dialog | Data hilang + SnackBar "Data berhasil dihapus" |
| Batal hapus | "Hapus" lalu "Batal" | Data tetap ada |
| Empty state | Hapus semua data | "Belum ada data. Silakan tambahkan data baru." |
| Form BAB 6 tetap jalan | Kirim form kosong | Validasi dan feedback tetap berfungsi |

## BAB 8 - API/Data Extension v1.1

Nama: Suci nur | NIM: [isi NIM]

### Sumber Data
Screen baru **Info Kampus** (`/info`, menu di Home) bisa memakai dua sumber, dipilih lewat tombol di layar:

| Sumber | Lokasi | Keterangan |
|---|---|---|
| REST API (default) | `https://jsonplaceholder.typicode.com/posts` (GET) | API publik latihan, data dummy, tanpa API key. Dibatasi 10 data. |
| Local JSON | `assets/data/campus_info.json` | Data buatan sendiri tentang layanan barang temuan kampus. Jalan tanpa internet. |

Fitur lama (CRUD barang hilang BAB 7, form BAB 6, navigasi BAB 5) tidak diubah dan tetap berjalan.

### Struktur JSON
Local JSON (buatan sendiri):
```json
{ "id": 1, "category": "Layanan", "title": "Pos Penitipan Barang Temuan", "description": "..." }
```
REST API (JSONPlaceholder):
```json
{ "userId": 1, "id": 1, "title": "...", "body": "..." }
```
`CampusInfo.fromJson` memetakan `description` **atau** `body` ke satu field `description`, sehingga satu model dipakai untuk dua sumber.

### Alur Request-Response
1. Screen dibuka -> `initState` memanggil loader (`CampusApiService.fetchInfos` atau `CampusLocalService.loadInfos`).
2. API: `http.get(url)` dengan timeout 10 detik -> cek `statusCode == 200` -> `jsonDecode` -> `List<CampusInfo>`.
3. Local JSON: `rootBundle.loadString(path)` -> `jsonDecode` -> `List<CampusInfo>` (parser sama: `parseCampusInfos`).
4. `FutureBuilder` memilih tampilan berdasarkan hasil Future.

### Struktur File Baru
```
assets/data/campus_info.json
lib/models/campus_info.dart            # model + fromJson
lib/services/campus_parser.dart        # parseCampusInfos + DataLoadException
lib/services/campus_api_service.dart   # GET REST API
lib/services/campus_local_service.dart # baca local JSON
lib/screens/campus_info_screen.dart    # FutureBuilder + 4 state
lib/widgets/info_card.dart
test/campus_info_test.dart
```

### Loading, Error, Empty, Data State
| State | Kapan | Tampilan |
|---|---|---|
| Loading | Future belum selesai | Progress indicator + "Memuat data..." |
| Error | Timeout, tidak ada koneksi, status bukan 200, JSON rusak, file tidak ada | Pesan jelas + tombol "Coba Lagi" |
| Empty | Berhasil dimuat tetapi list kosong | "Belum ada data tersedia." + tombol "Coba Lagi" |
| Data | Data tersedia | Daftar kartu informasi |

Untuk bukti error/empty tanpa mematikan internet, buka menu ikon labu (Mode uji state) di pojok kanan atas screen Info Kampus: **Simulasi error** atau **Simulasi data kosong**. Pilih **Normal** untuk kembali.

### Skenario Uji BAB 8
| Skenario | Aksi | Hasil yang diharapkan |
|---|---|---|
| Data API tampil | Home -> Info Kampus (internet aktif) | Loading, lalu 10 kartu dari JSONPlaceholder |
| Data local JSON tampil | Pilih "Local JSON" | Loading singkat, lalu 6 kartu layanan kampus |
| Error | Matikan internet / pilih "Simulasi error" | "Data gagal dimuat" + pesan + "Coba Lagi" |
| Coba lagi | Aktifkan internet, tekan "Coba Lagi" | Data tampil |
| Empty | Menu uji -> "Simulasi data kosong" | "Belum ada data tersedia." |
| Fitur lama | Buka Daftar Barang, Lapor, Profil | Tetap berjalan |

### Cara Menjalankan dan Menguji
```bash
flutter pub get
flutter run -d chrome
flutter test
```

### Bukti Running
Screenshot/video: [isi link] (data API, local JSON, loading, error, empty)

### Kendala dan Solusi
[isi sesuai pengalaman sendiri]

### Catatan AI
Lihat `AI_USAGE.md` (bagian BAB 8).

### Rencana Menuju BAB 9
Menambahkan validasi login dan keamanan dasar (privasi data, tidak menyimpan credential di repository).

## Build APK
```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Catatan Keamanan Data
Data yang digunakan merupakan data simulasi dan tidak memuat data pribadi nyata,
API key, token, password, credential, atau data sensitif. Nomor kontak pada mock
data adalah nomor contoh. API yang dipakai pada BAB 8 (JSONPlaceholder) bersifat
publik, tanpa autentikasi, dan tidak memerlukan API key.
