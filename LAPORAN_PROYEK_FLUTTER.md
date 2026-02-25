# LAPORAN PROYEK APLIKASI TO-DO LIST
## Universitas Muhammadiyah Semarang - Teknik Informatika

---

## 1. PENDAHULUAN

### 1.1 Latar Belakang
Dalam era digital saat ini, pengelolaan waktu menjadi semakin penting. Aplikasi manajemen tugas (to-do list) merupakan salah satu solusi teknologi yang membantu pengguna untuk mengatur dan melacak tugas-tugas harian mereka. 

Project ini dibangun menggunakan **Flutter** sebagai framework cross-platform yang memungkinkan aplikasi berjalan di Android dan iOS dengan satu codebase. Aplikasi ini menggunakan pendekatan **local-first** dimana semua data disimpan secara lokal di perangkat pengguna menggunakan Hive sebagai database NoSQL.

### 1.2 Ruang Lingkup
Aplikasi To-Do List ini memiliki fitur utama:
- Manajemen tugas (tambah, hapus, selesai)
- Penyimpanan data lokal dengan Hive
- Sistem autentikasi pengguna (login/register)
- Profil pengguna dengan foto
- Tampilan kalender tugas
- Riwayat tugas selesai

---

## 2. TUJUAN

### 2.1 Tujuan Umum
Membangun aplikasi manajemen tugas berbasis mobile yang dapat membantu pengguna dalam mengatur tugas harian mereka secara efektif.

### 2.2 Tujuan Khusus
1. **Manajemen Data Lokal** - Mengimplementasikan penyimpanan data menggunakan Hive NoSQL database
2. **Sistem Autentikasi** - Membuat sistem login dan register dengan SharedPreferences
3. **UI/UX yang Interaktif** - Membangun antarmuka pengguna yang responsif dan intuitif
4. **Pengelolaan File** - Mengimplementasikan penyimpanan gambar profil permanen
5. **Navigasi Multi-Screen** - Membuat alur navigasi yang jelas dari splash, onboarding, login, hingga home

---

## 3. TOOLS DAN TEKNOLOGI

### 3.1 Framework & Bahasa Pemrograman
| Komponen | Teknologi | Versi |
|----------|-----------|-------|
| Framework | Flutter | 3.x |
| Bahasa | Dart | 3.1.0 - 4.0.0 |
| IDE | VSCode / Android Studio | - |

### 3.2 Dependencies (Paket Flutter)
| Paket | Fungsi | Versi |
|-------|--------|-------|
| `hive` | Database NoSQL lokal | ^2.2.3 |
| `hive_flutter` | Integrasi Hive dengan Flutter | ^1.1.0 |
| `path_provider` | Akses direktori penyimpanan file | ^2.1.2 |
| `shared_preferences` | Penyimpanan key-value | ^2.2.2 |
| `image_picker` | Pemilihan gambar dari galeri/kamera | ^1.0.7 |
| `intl` | Format tanggal Bahasa Indonesia | ^0.18.1 |
| `cupertino_icons` | Ikon iOS | ^1.0.8 |

### 3.3 Dev Dependencies
| Paket | Fungsi | Versi |
|-------|--------|-------|
| `hive_generator` | Generate TypeAdapter untuk Hive | ^2.0.1 |
| `build_runner` | Build code generation | ^2.4.9 |
| `flutter_lints` | Linting Flutter | ^3.0.1 |

### 3.4 Struktur Direktori Project
```
lib/
├── main.dart                 # Entry point aplikasi
├── models/
│   ├── task_model.dart       # Model Task dengan Hive annotations
│   └── task_model.g.dart    # File generated (TypeAdapter)
├── screens/
│   ├── splash_screen.dart   # Layar splash dengan navigasi otomatis
│   ├── onboarding_screen.dart # Perkenalan aplikasi
│   ├── login_screen.dart    # Login & Register
│   └── home_screen.dart     # Main dashboard
├── services/
│   └── task_data.dart       # Service untuk operasi CRUD task
└── widgets/
    └── gradient_banner.dart # Widget banner gradient
```

---

## 4. DESAIN UI

### 4.1 Tema & Warna
Aplikasi menggunakan tema **Dark Mode** dengan palet warna berikut:

| Elemen | Warna | Kode Hex |
|--------|-------|----------|
| Background Utama | Dark Black | #121212 |
| Background Secondary | Dark Grey | #1E1E1E |
| Primary Color | Deep Purple | #6200EE |
| Secondary/Accent | Cyan | #00E5FF |
| Accent Alternatif | Magenta/Purple | #D500F9 |
| Text Primary | White | #FFFFFF |
| Text Secondary | Grey | #9E9E9E |
| Error/Delete | Red | #F44336 |

### 4.2 Wireframe/Layout Halaman

#### A. Splash Screen
- Logo aplikasi berbentuk checkmark dengan efek gradient
- Nama aplikasi: "Aplikasi ToDo List"
- Subtitle: "Your Personal Assistant"
- Loading indicator (CircularProgressIndicator)
- Durasi: 3 detik

#### B. Onboarding Screen
- 3 halaman perkenalan fitur
- tombol "Mulai" di halaman terakhir
- Skip button di pojok kanan atas

#### C. Login Screen
- Toggle antara Login dan Register
- Input: Username dan Password
- Tombol: MASUK / DAFTAR
- Animasi ikon sesuai mode

#### D. Home Screen (4 Tab)
1. **Tab 1 - Home**:
   - Header dengan sapaan + tanggal
   - Gradient Banner (Today's Focus)
   - List tugas aktif (swipe to delete)
   - FAB (+) untuk tambah tugas

2. **Tab 2 - Kalender**:
   - Horizontal scroll 7 hari ke depan
   - Indikator titik tugas per tanggal
   - Filter tugas berdasarkan tanggal

3. **Tab 3 - Riwayat**:
   - List tugas yang sudah selesai
   - Tombol restore untuk mengembalikan

4. **Tab 4 - Profil**:
   - Foto profil (dari galeri)
   - Nama & Status/Bio
   - Statistik: Total Selesai + Level
   - Info Developer

### 4.3 Komponen UI Khusus

#### Gradient Banner
```
LinearGradient:
- Colors: #7F00FF → #00E5FF
- Menampilkan tanggal hari ini (Bahasa Indonesia)
- Jumlah tugas aktif
```

#### Bottom Navigation
- 4 ikon: Home, Kalender, Riwayat, Profil
- Notched FAB di tengah untuk tambah tugas

---

## 5. IMPLEMENTASI

### 5.1 Konfigurasi Awal (main.dart)

```
dart
// Inisialisasi Hive
await Hive.initFlutter();
Hive.registerAdapter(TaskAdapter());
await Hive.openBox('dataBox');

// Inisialisasi intl untuk format tanggal Indonesia
await initializeDateFormatting('id_ID', null);
```

### 5.2 Model Data (task_model.dart)

```
dart
@HiveType(typeId: 0)
class Task {
  @HiveField(0)
  String title;
  
  @HiveField(1)
  String date;
  
  @HiveField(2)
  bool isDone;
  
  @HiveField(3)
  DateTime? completedTime;
}
```

### 5.3 Service Manajemen Tugas (task_data.dart)

Operasi yang tersedia:
- `addTask(title, date)` - Tambah tugas baru
- `toggleStatus(task)` - Tandai selesai/belum
- `deleteTask(task)` - Hapus tugas permanen
- `activeTasks` - Getter tugas aktif
- `historyTasks` - Getter riwayat selesai
- `totalCompleted` - Total tugas selesai

### 5.4 Fitur Login & Register

**Register:**
```
dart
// Simpan ke SharedPreferences
prefs.setString('registeredUser', username);
prefs.setString('registeredPass', password);
```

**Login:**
```
dart
// Validasi credentials
if (inputUser == savedUser && inputPass == savedPass) {
  await prefs.setBool('isLoggedIn', true);
  // Navigasi ke Home
}
```

### 5.5 Fitur Profil dengan Gambar

**Ambil gambar dari galeri:**
```
dart
final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

// Simpan permanen ke aplikasi documents
final String permanentPath = '${appDirectory.path}/$fileName';
final File savedImage = await File(pickedFile.path).copy(permanentPath);

// Simpan path ke Hive
await _profileBox.put(IMAGE_PATH_KEY, savedImage.path);
```

### 5.6 Navigasi Splash Screen

```
dart
void _checkStatus() async {
  // Cek Onboarding
  final bool onboardingCompleted = profileBox.get(ONBOARDING_COMPLETED_KEY) ?? false;
  
  // Cek Login
  final bool isLoggedIn = prefs.getBool(LOGIN_STATUS_KEY) ?? false;
  
  // Routing:
  // !onboarding → OnboardingScreen
  // !isLoggedIn  → LoginScreen
  // lainnya      → HomeScreen
}
```

---

## 6. HASIL

### 6.1 Fitur yang Berhasil Diimplementasikan

| No | Fitur | Status |
|----|-------|--------|
| 1 | Splash Screen dengan animasi | ✅ |
| 2 | Onboarding 3 halaman | ✅ |
| 3 | Login & Register | ✅ |
| 4 | Tambah tugas baru | ✅ |
| 5 | Hapus tugas (swipe & button) | ✅ |
| 6 | Tandai tugas selesai | ✅ |
| 7 | Filter tugas per tanggal | ✅ |
| 8 | Kalender 7 hari | ✅ |
| 9 | Riwayat tugas selesai | ✅ |
| 10 | Edit profil (nama, bio) | ✅ |
| 11 | Upload foto profil | ✅ |
| 12 | Logout dengan clear session | ✅ |
| 13 | Dark mode theme | ✅ |
| 14 | Format tanggal Indonesia | ✅ |

### 6.2 Screenshot Halaman

1. **Splash Screen** - Logo gradient + loading
2. **Onboarding** - 3 halaman fituran
3. **Login** - Form login/register
4. **Home** - Daftar tugas + gradient banner
5. **Kalender** - 7 hari horizontal scroll
6. **Riwayat** - Tugas selesai
7. **Profil** - Avatar, stats, info developer

### 6.3 Teknologi yang Digunakan

- **Flutter** - Cross-platform framework
- **Hive** - Local NoSQL database
- **SharedPreferences** - Session management
- **Image Picker** - Gallery access
- **Path Provider** - File system access
- **Intl** - Localization (tanggal Indonesia)

---

## 7. KESIMPULAN

### 7.1 Kesimpulan Umum
Aplikasi To-Do List berbasis Flutter ini berhasil dibangun dengan fitur-fitur utama yang telah direncanakan. Aplikasi ini menyediakan solusi manajemen tugas yang praktis dengan penyimpanan data lokal yang aman menggunakan Hive database.

### 7.2 Keunggulan Aplikasi
1. **Cross-platform** - Satu kode untuk Android & iOS
2. **Offline-first** - Tidak memerlukan internet
3. **Responsif** - Tampilan dark mode yang nyaman di mata
4. **User-friendly** - Navigasi intuitif dengan bottom navigation
5. **Fast** - Hive database sangat cepat untuk operasi read/write

### 7.3 Saran Pengembangan
Untuk pengembangan selanjutnya, dapat ditambahkan:
1. **Cloud Sync** - Sinkronisasi data ke cloud (Firebase)
2. **Notifikasi** - Reminder tugas harian
3. **Kategori Tugas** - Pengelompokan tugas (Work, Personal, dll)
4. **Dark/Light Toggle** - Pilihan tema
5. **Export/Import** - Backup data ke file
6. **Widget Android/iOS** - Home screen widget

---

## LAMPIRAN

### A. Daftar Paket (pubspec.yaml)
```
dependencies:
  flutter:
    sdk: flutter
  intl: ^0.18.1
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.2
  image_picker: ^1.0.7
  cupertino_icons: ^1.0.8
```

### B. Spesifikasi Development
- **SDK**: Flutter 3.x
- **Dart**: 3.1.0 - 4.0.0
- **Min SDK**: Android API 21 / iOS 12.0
- **Target**: Debug & Release

### C. Cara Menjalankan
```
bash
# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build

# Run aplikasi
flutter run
```

---

**Disusun oleh:** Faiz IT  
**Universitas:** Universitas Muhammadiyah Semarang  
**Jurusan:** Teknik Informatika  
**Tahun:** 2024
