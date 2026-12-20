import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helper.dart';
import 'replacement_detail_screen.dart';

class HistoryRecapScreen extends StatefulWidget {
  const HistoryRecapScreen({super.key});

  @override
  State<HistoryRecapScreen> createState() => _HistoryRecapScreenState();
}

class _HistoryRecapScreenState extends State<HistoryRecapScreen> {
  String _selectedStatus = 'Semua';

  static const _statusOptions = [
    {'label': 'Semua', 'value': 'Semua'},
    {'label': 'Diterima', 'value': 'diterima'},
    {'label': 'Menunggu', 'value': 'menunggu'},
    {'label': 'Ditolak', 'value': 'ditolak'},
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final allItems = store.replacements;

    final diterimaCount = allItems.where((p) => p.status == 'diterima').length;
    final menungguCount = allItems.where((p) => p.status == 'menunggu').length;
    final ditolakCount = allItems.where((p) => p.status == 'ditolak').length;

    final filtered = allItems.where((p) {
      if (_selectedStatus == 'Semua') return true;
      return p.status == _selectedStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Rekap Piket'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  DateHelper.bulanTahun(),
                  style: const TextStyle(
                    fontSize: 11.5,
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
          // Ringkasan bulanan
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.deepBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rekap Akademik ${DateHelper.tahunAkademik()}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${allItems.length} Penugasan Tercatat',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _summaryPill('Diterima', '$diterimaCount'),
                    const SizedBox(width: 8),
                    _summaryPill('Menunggu', '$menungguCount'),
                    const SizedBox(width: 8),
                    _summaryPill('Ditolak', '$ditolakCount'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Grafik distribusi sesi per hari
          _buildWeeklyChart(store),
          const SizedBox(height: 18),

          // Filter status
          const Text(
            'Riwayat Penugasan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _statusOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final opt = _statusOptions[i];
                final active = _selectedStatus == opt['value'];
                return ChoiceChip(
                  label: Text(opt['label']!),
                  selected: active,
                  onSelected: (_) =>
                      setState(() => _selectedStatus = opt['value']!),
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

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Center(
                child: Text(
                  'Tidak ada riwayat pada status ini.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...filtered.map((p) => _historyCard(context, p)),
        ],
      ),
    );
  }

  Widget _summaryPill(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(AppStore store) {
    const hariList = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];
    const labelSingkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];

    final counts = hariList
        .map((h) => store.schedules.where((j) => j.hari == h).length)
        .toList();
    final maxCount = counts.fold<int>(1, (a, b) => a > b ? a : b);

    return Container(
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
            'Distribusi Sesi Mengajar Pekan Ini',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Jumlah sesi terjadwal per hari kerja',
            style: TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(hariList.length, (i) {
              final c = counts[i];
              final barHeight = (c / maxCount) * 72 + 12;
              final isToday = hariList[i] == DateHelper.hariKerjaAktif();
              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$c',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isToday ? AppTheme.primaryBlue : AppTheme.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 34,
                      height: 84,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Container(
                        width: 34,
                        height: barHeight,
                        decoration: BoxDecoration(
                          gradient: isToday
                              ? const LinearGradient(
                                  colors: [
                                    AppTheme.primaryBlue,
                                    AppTheme.deepBlue,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                )
                              : null,
                          color: isToday ? null : AppTheme.softBlueBorder,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isToday ? AppTheme.softBlue : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        labelSingkat[i],
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color:
                              isToday ? AppTheme.primaryBlue : AppTheme.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(BuildContext context, Penugasan p) {
    Color badgeBg;
    Color badgeColor;
    String statusText;

    switch (p.status) {
      case 'diterima':
        badgeBg = AppTheme.successSoft;
        badgeColor = AppTheme.success;
        statusText = 'Diterima';
        break;
      case 'ditolak':
        badgeBg = AppTheme.dangerSoft;
        badgeColor = AppTheme.danger;
        statusText = 'Ditolak';
        break;
      default:
        badgeBg = AppTheme.warningSoft;
        badgeColor = AppTheme.warning;
        statusText = 'Menunggu';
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
                  Text(
                    p.id,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${p.mataPelajaran} • ${p.kelas}',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${p.guruPenggantiNama} menggantikan ${p.guruAsliNama}',
                style:
                    const TextStyle(fontSize: 12.5, color: AppTheme.bodyText),
              ),
              const SizedBox(height: 6),
              Text(
                '${p.tanggal} • ${p.jam}',
                style: const TextStyle(fontSize: 11.5, color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
