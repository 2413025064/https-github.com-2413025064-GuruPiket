import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';
import 'admin_schedule_screen.dart';
import 'replacement_search_screen.dart';
import '../utils/date_helper.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

typedef HariKartu = Map<String, String>;

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedDay = DateHelper.hariKerjaAktif();
  String _selectedTingkat = 'Semua (X-XII)';
  String _selectedGuru = 'Semua Guru';

  List<HariKartu> get _days {
    return DateHelper.pekanIni().map((item) {
      final dt = item['date'] as DateTime;
      final isToday = item['isToday'] == true;
      final bulanSingkat = DateHelper.formatTanggalSingkat(dt).split(' ')[1];
      return {
        'hari': item['hari'].toString(),
        'tgl': item['tanggal'].toString(),
        'sub': isToday ? 'Hari Ini' : bulanSingkat,
      };
    }).toList();
  }

  static const _tingkatOptions = ['Semua (X-XII)', 'X', 'XI', 'XII'];

  String _tingkatFromKelas(String kelas) {
    if (kelas.startsWith('XII')) return 'XII';
    if (kelas.startsWith('XI')) return 'XI';
    return 'X';
  }

  void _confirmDelete(Jadwal jadwal) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Sesi Jadwal?'),
        content: Text(
          'Sesi ${jadwal.mataPelajaran} (${jadwal.kelas}) akan dihapus dari jadwal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppStore>().deleteSchedule(jadwal.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Sesi jadwal berhasil dihapus.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isAdmin =
        (store.currentUser?.role ?? 'admin').toLowerCase() == 'admin';

    final guruOptions = [
      'Semua Guru',
      ...store.teachers.map((t) => t.nama),
    ];
    if (!guruOptions.contains(_selectedGuru)) {
      _selectedGuru = 'Semua Guru';
    }

    final daySchedules = store.schedules.where((j) {
      final matchDay = j.hari == _selectedDay;
      final matchTingkat = _selectedTingkat == 'Semua (X-XII)' ||
          _tingkatFromKelas(j.kelas) == _selectedTingkat;
      final matchGuru =
          _selectedGuru == 'Semua Guru' || j.guruNama == _selectedGuru;
      return matchDay && matchTingkat && matchGuru;
    }).toList();

    final needReplacementCount = daySchedules
        .where((j) => store.replacements
            .any((p) => p.guruAsliId == j.guruId && p.status == 'menunggu'))
        .length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Jadwal Pekan Ini'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              DateHelper.bulanTahun(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Strip Hari
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _days[index];
                final selected = item['hari'] == _selectedDay;
                return InkWell(
                  onTap: () => setState(() => _selectedDay = item['hari']!),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 74,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? const LinearGradient(
                              colors: [AppTheme.deepBlue, AppTheme.primaryBlue],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: selected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: selected
                          ? null
                          : Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['hari']!,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : AppTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['tgl']!,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppTheme.navy,
                          ),
                        ),
                        Text(
                          item['sub']!,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? const Color(0xFFDCE6FF)
                                : AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Filter Tingkat & Guru
          Row(
            children: [
              Expanded(
                child: _FilterBox(
                  label: 'Tingkat Kelas',
                  value: _selectedTingkat,
                  items: _tingkatOptions,
                  onChanged: (v) => setState(() => _selectedTingkat = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterBox(
                  label: 'Pengampu',
                  value: _selectedGuru,
                  items: guruOptions,
                  onChanged: (v) => setState(() => _selectedGuru = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (isAdmin) ...[
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AdminScheduleScreen(),
                  ),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                label: const Text('Tambah Sesi Jadwal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.deepBlue,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Summary Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 4.5,
                  backgroundColor: AppTheme.success,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${daySchedules.length} Sesi $_selectedDay',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                ),
                if (needReplacementCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.dangerSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$needReplacementCount Perlu Pengganti',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (daySchedules.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Center(
                child: Text(
                  'Belum ada sesi jadwal untuk filter ini.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...daySchedules.map((jadwal) {
              final needsReplacement = store.replacements.any(
                (p) => p.guruAsliId == jadwal.guruId && p.status == 'menunggu',
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${jadwal.jamMulai} - ${jadwal.jamSelesai} WIB',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepBlue,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: needsReplacement
                                ? AppTheme.dangerSoft
                                : AppTheme.successSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            needsReplacement
                                ? 'Perlu Pengganti'
                                : 'Sesuai Jadwal',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: needsReplacement
                                  ? AppTheme.danger
                                  : AppTheme.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      jadwal.mataPelajaran,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Kelas ${jadwal.kelas}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navy,
                        ),
                      ),
                    ),
                    const Divider(height: 20, color: AppTheme.cardBorder),
                    Row(
                      children: [
                        const Icon(
                          Icons.badge_outlined,
                          size: 18,
                          color: AppTheme.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            jadwal.guruNama,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy,
                            ),
                          ),
                        ),
                        if (needsReplacement)
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ReplacementSearchScreen(),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'Cari Pengganti',
                              style: TextStyle(fontSize: 12),
                            ),
                          )
                        else if (isAdmin) ...[
                          IconButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AdminScheduleScreen(
                                  existingJadwal: jadwal,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: AppTheme.navy,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmDelete(jadwal),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: AppTheme.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FilterBox extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterBox({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppTheme.muted),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isDense: true,
              isExpanded: true,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy,
              ),
              items: items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(i, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
