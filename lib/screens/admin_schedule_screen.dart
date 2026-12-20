import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';

class AdminScheduleScreen extends StatefulWidget {
  final Jadwal? existingJadwal;

  const AdminScheduleScreen({super.key, this.existingJadwal});

  @override
  State<AdminScheduleScreen> createState() => _AdminScheduleScreenState();
}

class _AdminScheduleScreenState extends State<AdminScheduleScreen> {
  String? _selectedGuruId;
  late String _selectedMapel;
  late String _selectedKelas;
  late String _selectedHari;
  late TimeOfDay _jamMulai;
  late TimeOfDay _jamSelesai;

  static const _mapelOptions = [
    'Matematika Wajib',
    'Matematika Peminatan',
    'Fisika Dasar',
    'Bahasa Inggris',
    'Bahasa Indonesia',
    'Informatika & Pemrograman',
  ];

  static const _kelasOptions = [
    'X-E1',
    'X-E2',
    'X-E3',
    'XI-MIPA 1',
    'XI-MIPA 2',
    'XI-IPS 1',
    'XII-MIPA 1',
    'XII-MIPA 2',
  ];

  static const _hariOptions = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

  @override
  void initState() {
    super.initState();
    final j = widget.existingJadwal;
    _selectedGuruId = j?.guruId;
    _selectedMapel = j != null && _mapelOptions.contains(j.mataPelajaran)
        ? j.mataPelajaran
        : _mapelOptions.first;
    _selectedKelas =
        j != null && _kelasOptions.contains(j.kelas) ? j.kelas : 'XI-MIPA 1';
    _selectedHari =
        j != null && _hariOptions.contains(j.hari) ? j.hari : 'Selasa';
    _jamMulai = _parseTime(j?.jamMulai ?? '08:45');
    _jamSelesai = _parseTime(j?.jamSelesai ?? '10:15');
  }

  TimeOfDay _parseTime(String raw) {
    final parts = raw.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 8 : 8;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 45 : 45;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTime(TimeOfDay t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _jamMulai : _jamSelesai,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _jamMulai = picked;
        } else {
          _jamSelesai = picked;
        }
      });
    }
  }

  void _save(List<Guru> teachers) {
    final store = context.read<AppStore>();
    final guru = teachers.firstWhere(
      (t) => t.id == _selectedGuruId,
      orElse: () => teachers.first,
    );

    final jadwal = Jadwal(
      id: widget.existingJadwal?.id ??
          'j-${DateTime.now().millisecondsSinceEpoch}',
      guruId: guru.id,
      guruNama: guru.nama,
      mataPelajaran: _selectedMapel,
      kelas: _selectedKelas,
      hari: _selectedHari,
      jamMulai: _formatTime(_jamMulai),
      jamSelesai: _formatTime(_jamSelesai),
    );

    if (widget.existingJadwal != null) {
      store.updateSchedule(jadwal);
    } else {
      store.addSchedule(jadwal);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingJadwal != null
              ? 'Jadwal berhasil diperbarui.'
              : 'Jadwal baru berhasil disimpan.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final teachers = context.watch<AppStore>().teachers;
    final activeGuru = teachers.firstWhere(
      (t) => t.id == _selectedGuruId,
      orElse: () => teachers.first,
    );
    _selectedGuruId = activeGuru.id;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          widget.existingJadwal != null
              ? 'Edit Jadwal Mengajar'
              : 'Tambah Jadwal Mengajar',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Guru *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: activeGuru.id,
                  items: teachers
                      .map(
                        (g) => DropdownMenuItem(
                          value: g.id,
                          child: Text(g.nama, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedGuruId = v),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mata Pelajaran *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedMapel,
                  items: _mapelOptions
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedMapel = v);
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kelas *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedKelas,
                  items: _kelasOptions
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedKelas = v);
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'Hari Mengajar *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _hariOptions.map((hari) {
                    final selected = hari == _selectedHari;
                    return ChoiceChip(
                      label: Text(hari),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedHari = hari),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(isStart: true),
                        icon: const Icon(Icons.access_time_rounded, size: 17),
                        label: Text('Mulai: ${_formatTime(_jamMulai)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(isStart: false),
                        icon: const Icon(Icons.access_time_rounded, size: 17),
                        label: Text('Selesai: ${_formatTime(_jamSelesai)}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _save(teachers),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Simpan Jadwal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.deepBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
