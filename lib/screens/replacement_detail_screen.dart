import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_store.dart';
import '../theme/app_theme.dart';

class ReplacementDetailScreen extends StatelessWidget {
  final String requestId;

  const ReplacementDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final item = store.getReplacementById(requestId);

    if (item == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text('Detail Penugasan')),
        body: const Center(
          child: Text(
            'Data penugasan tidak ditemukan.',
            style: TextStyle(color: AppTheme.muted),
          ),
        ),
      );
    }

    Color statusBg;
    Color statusColor;
    String statusTitle;

    switch (item.status) {
      case 'diterima':
        statusBg = AppTheme.successSoft;
        statusColor = AppTheme.success;
        statusTitle = 'Penugasan Diterima';
        break;
      case 'ditolak':
        statusBg = AppTheme.dangerSoft;
        statusColor = AppTheme.danger;
        statusTitle = 'Penugasan Ditolak';
        break;
      default:
        statusBg = AppTheme.warningSoft;
        statusColor = AppTheme.warning;
        statusTitle = 'Menunggu Konfirmasi';
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Detail Penugasan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header status & ID
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.softBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'ID: ${item.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        statusTitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${item.mataPelajaran} — Kelas ${item.kelas}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: AppTheme.muted),
                    const SizedBox(width: 6),
                    Text(
                      item.tanggal,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.bodyText,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(Icons.access_time_rounded,
                        size: 14, color: AppTheme.muted),
                    const SizedBox(width: 6),
                    Text(
                      item.jam,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.bodyText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Informasi Pengampu & Pengganti
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Pengampu & Pengganti',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 14),
                _infoRow(
                  Icons.person_off_rounded,
                  'Guru Pengampu Asli',
                  item.guruAsliNama,
                ),
                const Divider(height: 22),
                _infoRow(
                  Icons.person_pin_circle_rounded,
                  'Guru Pengganti Ditugaskan',
                  item.guruPenggantiNama,
                ),
                const Divider(height: 22),
                _infoRow(
                  Icons.class_rounded,
                  'Kelas & Mata Pelajaran',
                  '${item.kelas} • ${item.mataPelajaran}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Catatan Instruksi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.softBlueBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Instruksi Pembelajaran',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Mohon lakukan presensi siswa di awal sesi dan lanjutkan pembahasan materi sesuai modul pekan ini. Hubungi Wakil Kurikulum jika ada kendala di kelas.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppTheme.bodyText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Tombol aksi terima / tolak
          if (item.status == 'menunggu')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      store.updateReplacementStatus(item.id, 'ditolak');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Penugasan ditandai sebagai ditolak.'),
                        ),
                      );
                    },
                    icon:
                        const Icon(Icons.close_rounded, color: AppTheme.danger),
                    label: const Text(
                      'Tolak Tugas',
                      style: TextStyle(color: AppTheme.danger),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.danger),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      store.updateReplacementStatus(item.id, 'diterima');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Penugasan berhasil diterima!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Terima Tugas'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
