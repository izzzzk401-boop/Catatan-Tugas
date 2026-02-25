// lib/screens/home_screen.dart

import 'dart:io'; // Wajib untuk menghandle file gambar
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:image_picker/image_picker.dart';

// ⭐️ Import Hive, Path Provider, & Shared Preferences
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Buat Logout

import '../services/task_data.dart';
import '../models/task_model.dart';
import '../widgets/gradient_banner.dart';
import 'login_screen.dart'; // Import buat navigasi balik ke Login

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ⭐️ AKSES HIVE BOX & DEFINISIKAN KUNCI
  final _profileBox = Hive.box('dataBox');
  static const String NAME_KEY = 'profileName';
  static const String UNIV_KEY = 'profileUniv';
  static const String IMAGE_PATH_KEY = 'profileImagePath';

  int _currentIndex = 0;
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  // --- STATE PROFIL (DATA PENGGUNA - Menggunakan Nilai Default) ---
  String _username = "Faiz";
  String _univ = "Informatics Student";
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  String? _selectedDateFilter;

  // ⭐️ FUNGSI MUAT DATA DARI HIVE
  void _loadProfileData() {
    // 1. Muat data teks
    String loadedName = _profileBox.get(NAME_KEY, defaultValue: "Faiz");
    String loadedUniv = _profileBox.get(UNIV_KEY, defaultValue: "Informatics Student");

    // 2. Muat Path Gambar
    String? imagePath = _profileBox.get(IMAGE_PATH_KEY);

    setState(() {
      _username = loadedName;
      _univ = loadedUniv;

      // 3. Cek path, jika valid, buat objek File
      if (imagePath != null && File(imagePath).existsSync()) {
        _profileImage = File(imagePath);
      } else {
        _profileImage = null;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    // ⭐️ Panggil fungsi loading data saat inisialisasi
    _loadProfileData();
  }

  void _refresh() {
    setState(() {});
  }

  // ⭐️ LOGIKA LOGOUT (HAPUS SESI & KELUAR)
  void _handleLogout() async {
    // 1. Tampilkan dialog konfirmasi biar gak kepencet
    bool confirm = await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: const Text("Logout?", style: TextStyle(color: Colors.white)),
            content: const Text("Yakin mau keluar dari aplikasi?", style: TextStyle(color: Colors.grey)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Keluar", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      // 2. Hapus data login di Shared Preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Hapus semua key (termasuk isLoggedIn)

      if (!mounted) return;

      // 3. Lempar balik ke Login Screen & Hapus History Navigasi
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // ⭐️ LOGIKA AMBIL GAMBAR (UPLOAD & SIMPAN PERMANEN)
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // 1. Tentukan Direktori Aplikasi Permanen
      final Directory appDirectory = await getApplicationDocumentsDirectory();
      // 2. Buat nama file unik
      final String fileName = 'profile_pic_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String permanentPath = '${appDirectory.path}/$fileName';

      // 3. Salin File Sementara ke lokasi permanen
      final File savedImage = await File(pickedFile.path).copy(permanentPath);

      // 4. ⭐️ Simpan Path PERMANEN ke Hive
      await _profileBox.put(IMAGE_PATH_KEY, savedImage.path);

      setState(() {
        _profileImage = savedImage;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto profil berhasil diupdate! 📸")),
      );
    }
  }

  // ⭐️ LOGIKA EDIT PROFIL (SIMPAN TULISAN PERMANEN)
  void _showEditProfileDialog() {
    TextEditingController nameController = TextEditingController(text: _username);
    TextEditingController roleController = TextEditingController(text: _univ);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Profil", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar Picker di dalam Dialog
            GestureDetector(
              onTap: () {
                // Saat klik foto di dialog, tutup dialog lalu panggil picker
                Navigator.pop(ctx);
                _pickImage();
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF6200EE),
                    backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                    child: _profileImage == null ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xFF00E5FF), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, size: 16, color: Colors.black),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Nama Panggilan",
                labelStyle: const TextStyle(color: Colors.grey),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF6200EE))),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: roleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Status / Bio",
                labelStyle: const TextStyle(color: Colors.grey),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF6200EE))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6200EE)),
            onPressed: () {
              setState(() {
                _username = nameController.text;
                _univ = roleController.text;

                // ⭐️ LOGIKA SIMPAN TULISAN KE HIVE
                _profileBox.put(NAME_KEY, _username);
                _profileBox.put(UNIV_KEY, _univ);
              });
              Navigator.pop(ctx);
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- LOGIKA SIMPAN TUGAS ---
  void _handleSimpan() {
    final String judul = _taskController.text.trim();
    String tanggal = _dateController.text.trim();

    if (judul.isEmpty) return;
    if (tanggal.isEmpty) {
      tanggal = DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
    }

    Navigator.pop(context);
    // TaskData sudah terintegrasi Hive, jadi ini otomatis simpan
    TaskData.addTask(judul, tanggal);
    _taskController.clear();
    _dateController.clear();
    _refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Tugas tersimpan! Cek kalender ya. 📅"),
        backgroundColor: const Color(0xFF6200EE),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- LOGIKA KONFIRMASI HAPUS & SELESAI ---
  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: const Text("Hapus Tugas?", style: TextStyle(color: Colors.white)),
            content: const Text("Tugas ini akan dihapus permanen.", style: TextStyle(color: Colors.grey)),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Hapus", style: TextStyle(color: Colors.white))),
            ],
          ),
        ) ??
        false;
  }

  void _confirmComplete(Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Tugas Selesai?", style: TextStyle(color: Colors.white)),
        content: Text("Tugas '${task.title}' akan dipindah ke Riwayat.", style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Belum", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF)),
            onPressed: () {
              Navigator.pop(ctx);
              TaskData.toggleStatus(task);
              _refresh();
            },
            child: const Text("Ya, Selesai!", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- BOTTOM SHEET INPUT ---
  void _showInputForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, top: 30, left: 25, right: 25),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Buat Tugas Baru", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 20),
            TextField(
              controller: _taskController,
              style: const TextStyle(color: Colors.black),
              decoration: const InputDecoration(
                hintText: "Contoh: Meeting Proyek",
                hintStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF6200EE), width: 2)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _dateController,
              readOnly: true,
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFF6200EE), onPrimary: Colors.white, surface: Color(0xFF1E1E1E))),
                      child: child!,
                    );
                  },
                );
                if (pickedDate != null) {
                  setState(() {
                    _dateController.text = DateFormat('dd MMMM yyyy', 'id_ID').format(pickedDate);
                  });
                }
              },
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.calendar_today, color: Color(0xFF6200EE)),
                hintText: "Pilih Tanggal",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _handleSimpan,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6200EE), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 5),
                child: const Text("SIMPAN TUGAS", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget currentView;
    switch (_currentIndex) {
      case 0:
        currentView = _buildActiveTasks();
        break;
      case 1:
        currentView = _buildCalendarView();
        break;
      case 2:
        currentView = _buildHistoryTasks();
        break;
      case 3:
        currentView = _buildProfileView();
        break;
      default:
        currentView = _buildActiveTasks();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              Expanded(child: currentView),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showInputForm,
        backgroundColor: const Color(0xFF6200EE),
        elevation: 10,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E1E1E),
        shape: const CircularNotchedRectangle(),
        notchMargin: 10.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [_buildNavIcon(Icons.home_filled, 0), const SizedBox(width: 20), _buildNavIcon(Icons.calendar_month_rounded, 1)]),
              Row(children: [_buildNavIcon(Icons.history_edu_rounded, 2), const SizedBox(width: 20), _buildNavIcon(Icons.person, 3)]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index) {
    bool isActive = _currentIndex == index;
    return IconButton(
      icon: Icon(icon, color: isActive ? const Color(0xFF00E5FF) : Colors.grey, size: 28, shadows: isActive ? [Shadow(color: const Color(0xFF00E5FF).withOpacity(0.6), blurRadius: 10)] : null),
      onPressed: () => setState(() {
        _currentIndex = index;
        _selectedDateFilter = null;
      }),
    );
  }

  // ⭐️ HEADER DENGAN TOMBOL LOGOUT BARU
  Widget _buildHeader() {
    String tanggalSekarang = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());
    var jam = DateTime.now().hour;
    String sapaan = (jam >= 11 && jam < 15) ? "Selamat Siang" : (jam >= 15 && jam < 18) ? "Selamat Sore" : (jam >= 18) ? "Selamat Malam" : "Selamat Pagi";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Bagian Kiri: Teks Sapaan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tanggalSekarang.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.5)),
                  const SizedBox(height: 5),
                  Text("$sapaan, $_username! 👋", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),

            // Bagian Kanan: Profil & Logout
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 3),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF00E5FF)),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.black,
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null ? const Icon(Icons.person, color: Colors.white) : null,
                    ),
                  ),
                ),
                const SizedBox(width: 15),

                // TOMBOL LOGOUT BARU
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 24),
                    onPressed: _handleLogout,
                    tooltip: "Keluar",
                  ),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 20),
        if (_currentIndex == 0) GradientBanner(taskCount: TaskData.activeTasks.length),
      ],
    );
  }

  // === HALAMAN 1: TUGAS AKTIF ===
  Widget _buildActiveTasks() {
    List<Task> tasks = TaskData.activeTasks;
    if (_selectedDateFilter != null) tasks = tasks.where((t) => t.date == _selectedDateFilter).toList();

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.rocket_launch, size: 80, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 20),
            Text(_selectedDateFilter == null ? "Semua Tuntas!" : "Kosong di tanggal ini", style: const TextStyle(color: Colors.white70, fontSize: 18)),
            if (_selectedDateFilter != null)
              TextButton(onPressed: () => setState(() => _selectedDateFilter = null), child: const Text("Tampilkan Semua", style: TextStyle(color: Color(0xFF00E5FF))))
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Dismissible(
          key: ValueKey(task),
          direction: DismissDirection.endToStart,
          confirmDismiss: (direction) async => await _confirmDelete(context),
          onDismissed: (_) {
            TaskData.deleteTask(task);
            _refresh();
          },
          background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), decoration: BoxDecoration(color: Colors.red.shade900, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.delete, color: Colors.white)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16), border: Border(left: BorderSide(color: task.date == _selectedDateFilter ? const Color(0xFF00E5FF) : Colors.transparent, width: 4))),
            child: ListTile(
              leading: GestureDetector(
                onTap: () => _confirmComplete(task),
                child: Container(width: 24, height: 24, decoration: BoxDecoration(border: Border.all(color: const Color(0xFF00E5FF), width: 2), borderRadius: BorderRadius.circular(6))),
              ),
              title: Text(task.title, style: const TextStyle(color: Colors.white)),
              subtitle: Text(task.date, style: TextStyle(color: Colors.grey[600])),
              trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () async {
                    if (await _confirmDelete(context)) {
                      TaskData.deleteTask(task);
                      _refresh();
                    }
                  }),
            ),
          ),
        );
      },
    );
  }

  // === HALAMAN 2: KALENDER SINKRON ===
  Widget _buildCalendarView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Jadwal 7 Hari Kedepan", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(7, (index) {
              DateTime date = DateTime.now().add(Duration(days: index));
              String dateString = DateFormat('dd MMMM yyyy', 'id_ID').format(date);
              String dayName = DateFormat('EEE', 'id_ID').format(date).toUpperCase();
              String dayNumber = DateFormat('d').format(date);
              bool hasTask = TaskData.activeTasks.any((t) => t.date == dateString);
              bool isSelected = _selectedDateFilter == dateString;

              return GestureDetector(
                onTap: () => setState(() => _selectedDateFilter = (_selectedDateFilter == dateString) ? null : dateString),
                child: Container(
                  margin: const EdgeInsets.only(right: 15),
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  decoration: BoxDecoration(color: isSelected ? const Color(0xFF6200EE) : const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(20), border: isSelected ? Border.all(color: const Color(0xFF00E5FF), width: 2) : null),
                  child: Column(children: [
                    Text(dayName, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(dayNumber, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: hasTask ? const Color(0xFF00E5FF) : Colors.transparent, shape: BoxShape.circle))
                  ]),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 30),
        Expanded(child: _buildActiveTasks()),
      ],
    );
  }

  // === HALAMAN 3: RIWAYAT ===
  Widget _buildHistoryTasks() {
    final tasks = TaskData.historyTasks;
    if (tasks.isEmpty) return const Center(child: Text("Belum ada riwayat.", style: TextStyle(color: Colors.grey)));
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: const Color(0xFF1E1E1E).withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.grey),
            title: Text(task.title, style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
            subtitle: Text("Deadline: ${task.date}", style: const TextStyle(color: Colors.grey, fontSize: 10)),
            trailing: IconButton(
                icon: const Icon(Icons.restore, color: Color(0xFF00E5FF)),
                onPressed: () {
                  TaskData.toggleStatus(task);
                  _refresh();
                }),
          ),
        );
      },
    );
  }

  // === HALAMAN 4: PROFIL INTERAKTIF & ABOUT DEV ===
  Widget _buildProfileView() {
    int total = TaskData.totalCompleted;
    String level = total > 10 ? "PRO MASTER" : (total > 5 ? "RAJIN" : "PEMULA");

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          // --- AVATAR & EDIT ---
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF6200EE), Color(0xFF00E5FF)])),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: const Color(0xFF1E1E1E),
                  // Menggunakan _profileImage yang dimuat dari Hive/File System
                  backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null ? const Icon(Icons.person, size: 60, color: Colors.white) : null,
                ),
              ),
              GestureDetector(
                onTap: _pickImage, // Tombol Cepat Ganti Foto
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt, color: Color(0xFF6200EE), size: 20),
                ),
              )
            ],
          ),
          const SizedBox(height: 20),

          // --- NAMA & EDIT BUTTON ---
          Text(_username, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(_univ, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _showEditProfileDialog,
            icon: const Icon(Icons.edit, size: 16),
            label: const Text("Edit Profil"),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF00E5FF), side: const BorderSide(color: Color(0xFF00E5FF))),
          ),

          const SizedBox(height: 30),

          // --- STATISTIK ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatCard("Total Selesai", "$total"),
              const SizedBox(width: 20),
              _buildStatCard("Level", level, isWide: true),
            ],
          ),

          const SizedBox(height: 40),

          // --- KARTU DEVELOPER (UNIMUS STYLE) ---
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade900, const Color(0xFF6200EE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                const Icon(Icons.code, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text("DEVELOPER INFO", style: TextStyle(color: Colors.white70, letterSpacing: 2, fontSize: 12)),
                const SizedBox(height: 10),
                const Text("Faiz IT", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const Text("Informatics Engineering", style: TextStyle(color: Colors.white70)),
                const Divider(color: Colors.white24, height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.school, color: Colors.white, size: 18),
                    SizedBox(width: 10),
                    Text("Universitas Muhammadiyah Semarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, {bool isWide = false}) {
    return Container(
      width: isWide ? 150 : 110,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.withOpacity(0.1))),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: isWide ? 16 : 32, fontWeight: FontWeight.bold, color: isWide ? const Color(0xFF00E5FF) : Colors.white)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}