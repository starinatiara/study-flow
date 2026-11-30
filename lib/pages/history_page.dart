import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/tugas_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/common_widgets.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final Stream<List<Task>> _stream = TugasService.daftarRiwayat();
  final _searchCtrl = TextEditingController(); // BARU
  String _query = ''; // BARU

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Ambil tugas selesai, saring berdasarkan nama, terbaru di atas
  List<Task> _selesai(List<Task> all) {
    final q = _query.trim().toLowerCase();
    final list = all
        .where((t) => t.done && (q.isEmpty || t.title.toLowerCase().contains(q)))
        .toList();
    list.sort((a, b) {
      final x = a.tanggalSelesai, y = b.tanggalSelesai;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });
    return list;
  }

  // BARU: kolom pencarian
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _query = v),
          style: const TextStyle(fontSize: 11),
          decoration: InputDecoration(
            hintText: 'Cari nama tugas...',
            hintStyle: const TextStyle(fontSize: 11, color: AppColors.grey),
            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.grey),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 16, color: AppColors.grey),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _item(Task t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          width: 20, height: 20,
          decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 13, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Row(children: [
              TagChip(t.course, t.tagBg, t.tagFg),
              const SizedBox(width: 6),
              Text(
                t.tanggalSelesai != null ? t.teksSelesai : 'Selesai',
                style: const TextStyle(fontSize: 8, color: AppColors.green, fontWeight: FontWeight.w600),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 22),
          decoration: const BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Study Flow', style: TextStyle(fontSize: 10)),
            Text('Riwayat Tugas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text('Tugas yang sudah kamu selesaikan', style: TextStyle(fontSize: 10)),
          ]),
        ),
        _searchBar(), // BARU
        Expanded(
          child: StreamBuilder<List<Task>>(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Gagal memuat riwayat (${snap.error})', style: const TextStyle(fontSize: 11)));
              }
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = _selesai(snap.data ?? []);
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    _query.trim().isEmpty ? 'Belum ada tugas selesai' : 'Tugas tidak ditemukan', // BARU
                    style: const TextStyle(fontSize: 11, color: AppColors.grey),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                children: items.map(_item).toList(),
              );
            },
          ),
        ),
      ]),
      bottomNavigationBar: const AppBottomNav(current: 2),
    );
  }
}