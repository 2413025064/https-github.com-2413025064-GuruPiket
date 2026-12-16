import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helper.dart';
import 'replacement_detail_screen.dart';

class ReplacementSearchScreen extends StatefulWidget {
  const ReplacementSearchScreen({super.key});

  @override
  State<ReplacementSearchScreen> createState() =>
      _ReplacementSearchScreenState();
}

class _ReplacementSearchScreenState extends State<ReplacementSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedMapel = 'Semua';
  bool _onlyAvailable = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openAssignSheet(BuildContext context, AppStore store, Guru pengganti) {
    final schedules = store.schedules;
    if (schedules.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada jadwal yang tersedia.')),
      );
      return;
    }

    Jadwal selectedSchedule = schedules.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.cardBorder,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tugaskan Guru Pengganti',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pengganti: ${pengganti.nama} (${pengganti.mataPelajaran})',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pilih Sesi Jadwal yang Digantikan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Jadwal>(
                    initialValue: selectedSchedule,
                    isExpanded: true,
                    items: schedules.map((j) {
                      return DropdownMenuItem(
                        value: j,
                        child: Text(
                          '${j.kelas} • ${j.mataPelajaran} (${j.jamMulai}-${j.jamSelesai}) - ${j.guruNama}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => selectedSchedule = val);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final now = DateTime.now();
                            final newId =
                                'TGS-${now.year}-${now.millisecondsSinceEpoch.toString().substring(9)}';
                            final penugasan = Penugasan(
                              id: newId,
                              guruPenggantiId: pengganti.id,
                              guruPenggantiNama: pengganti.nama,
                              guruAsliId: selectedSchedule.guruId,
                              guruAsliNama: selectedSchedule.guruNama,
                              mataPelajaran: selectedSchedule.mataPelajaran,
                              kelas: selectedSchedule.kelas,
                              tanggal: DateHelper.formatTanggal(now),
                              jam:
                                  '${selectedSchedule.jamMulai} - ${selectedSchedule.jamSelesai}',
                              status: 'menunggu',
                            );
                            store.addReplacement(penugasan);
                            Navigator.pop(sheetCtx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ReplacementDetailScreen(requestId: newId),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Kirim Penugasan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isAdmin = store.currentUser?.userRole == UserRole.admin;
    final query = _searchCtrl.text.trim().toLowerCase();

    final mapelList = <String>{
      'Semua',
      ...store.teachers
          .map((g) => g.mataPelajaran)
          .where((m) => m.isNotEmpty),
    }.toList();

    final candidates = store.teachers.where((g) {
      if (!g.aktif) return false;
      if (_onlyAvailable && !g.tersedia) return false;
      if (_selectedMapel != 'Semua' && g.mataPelajaran != _selectedMapel) {
        return false;
      }
      if (query.isNotEmpty &&
          !g.nama.toLowerCase().contains(query) &&
          !g.mataPelajaran.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Cari Guru Pengganti'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${candidates.length} Tersedia',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner tanggal realtime
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.deepBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateHelper.formatTanggalLengkap(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${store.perluPenggantiCount} Penugasan Menunggu Konfirmasi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Daftar Penugasan Berjalan
          const Text(
            'Daftar Penugasan Piket',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 10),
          if (store.replacements.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Center(
                child: Text(
                  'Belum ada penugasan pengganti.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...store.replacements.map((p) => _buildReplacementCard(context, p)),

          const SizedBox(height: 22),

          // Rekomendasi Guru Kosong / Tersedia
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekomendasi Guru Pengganti',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              FilterChip(
                label: const Text('Tersedia saja'),
                selected: _onlyAvailable,
                onSelected: (v) => setState(() => _onlyAvailable = v),
                selectedColor: AppTheme.softBlue,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _onlyAvailable ? AppTheme.primaryBlue : AppTheme.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Cari nama guru atau mata pelajaran...',
              prefixIcon: Icon(Icons.search_rounded, color: AppTheme.muted),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: mapelList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final m = mapelList[i];
                final active = _selectedMapel == m;
                return ChoiceChip(
                  label: Text(m),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedMapel = m),
                  selectedColor: AppTheme.primaryBlue,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppTheme.bodyText,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          if (candidates.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Center(
                child: Text(
                  'Tidak ada guru yang cocok dengan filter.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...candidates.map(
              (guru) => _buildCandidateCard(context, store, guru, isAdmin),
            ),
        ],
      ),
    );
  }

  Widget _buildReplacementCard(BuildContext context, Penugasan p) {
    Color badgeBg;
    Color badgeText;
    String statusLabel;

    switch (p.status) {
      case 'diterima':
        badgeBg = AppTheme.successSoft;
        badgeText = AppTheme.success;
        statusLabel = 'Diterima';
        break;
      case 'ditolak':
        badgeBg = AppTheme.dangerSoft;
        badgeText = AppTheme.danger;
        statusLabel = 'Ditolak';
        break;
      default:
        badgeBg = AppTheme.warningSoft;
        badgeText = AppTheme.warning;
        statusLabel = 'Menunggu';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReplacementDetailScreen(requestId: p.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${p.mataPelajaran} • ${p.kelas}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Pengganti: ${p.guruPenggantiNama}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.bodyText,
                ),
              ),
              Text(
                'Menggantikan: ${p.guruAsliNama}',
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 13, color: AppTheme.muted),
                  const SizedBox(width: 5),
                  Text(
                    '${p.tanggal} • ${p.jam}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                  const Spacer(),
                  const Text(
                    'Lihat Detail →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCandidateCard(
    BuildContext context,
    AppStore store,
    Guru guru,
    bool isAdmin,
  ) {
    final initial = guru.nama.isNotEmpty ? guru.nama[0].toUpperCase() : 'G';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.softBlue,
            child: Text(
              initial,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guru.nama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${guru.mataPelajaran} • ${guru.tersedia ? 'Siap Piket' : 'Sedang Mengajar'}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: guru.tersedia ? AppTheme.success : AppTheme.muted,
                  ),
                ),
              ],
            ),
          ),
          if (isAdmin)
            ElevatedButton(
              onPressed: () => _openAssignSheet(context, store, guru),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              child: const Text('Pilih'),
            ),
        ],
      ),
    );
  }
}