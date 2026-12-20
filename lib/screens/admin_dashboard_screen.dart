import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import 'admin_teachers_screen.dart';
import 'replacement_search_screen.dart';
import 'schedule_screen.dart';
import '../utils/date_helper.dart';

class AdminDashboardScreen extends StatelessWidget {
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  const AdminDashboardScreen({
    super.key,
    this.onOpenNotifications,
    this.onOpenProfile,
  });

  static const Color _primaryBlue = Color(0xFF1D5BF0);
  static const Color _deepBlue = Color(0xFF0A47B5);
  static const Color _background = Color(0xFFF6F8FC);
  static const Color _softBlue = Color(0xFFEDF2FF);
  static const Color _softBlueBorder = Color(0xFFDCE5FF);
  static const Color _cardBorder = Color(0xFFE9EEF8);
  static const Color _navy = Color(0xFF111B33);
  static const Color _muted = Color(0xFF64748B);
  static const Color _success = Color(0xFF15803D);
  static const Color _successSoft = Color(0xFFDCFCE7);
  static const Color _danger = Color(0xFFDC2626);
  static const Color _dangerSoft = Color(0xFFFEE2E2);

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final user = store.currentUser;
    final replacements = store.replacements;
    final totalGuru = store.totalGuruAktif;
    final sesiHariIni = store.schedules.length;
    final perluGuru = store.perluPenggantiCount;
    final coverage =
        perluGuru == 0 ? 100 : (100 - perluGuru * 13).clamp(60, 99);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _primaryBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'GuruPiket',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Beranda',
                          style: TextStyle(
                            fontSize: 18,
                            color: _navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onOpenNotifications,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: _navy,
                      size: 25,
                    ),
                  ),
                  InkWell(
                    onTap: onOpenProfile,
                    borderRadius: BorderRadius.circular(20),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: _deepBlue,
                      child: Text(
                        (user?.nama.isNotEmpty == true ? user!.nama[0] : 'A')
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  // Status Bar
                  Container(
                    color: _softBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(radius: 4.5, backgroundColor: _success),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Mode Terhubung • Data dummy aktif',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _navy,
                            ),
                          ),
                        ),
                        Icon(Icons.sync_rounded, size: 18, color: _primaryBlue),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Selamat pagi, Admin',
                                          style: TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: _navy,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(
                                        Icons.verified_rounded,
                                        color: _primaryBlue,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${user?.nama.isNotEmpty == true ? user!.nama : 'Drs. H. Mulyadi, M.Pd'} (Wakil Kurikulum)',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: _muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _softBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'SMAN 1 Sumberjaya',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _deepBlue,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // 3 KPI Cards
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.groups_rounded,
                                iconBg: _softBlue,
                                iconColor: _primaryBlue,
                                value: '$totalGuru',
                                valueColor: _navy,
                                label: 'Total Guru',
                                accentColor: _softBlueBorder,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const AdminTeachersScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.calendar_today_rounded,
                                iconBg: _softBlue,
                                iconColor: _primaryBlue,
                                value: '$sesiHariIni',
                                valueColor: _navy,
                                label: 'Total Jadwal',
                                accentColor: _softBlueBorder,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ScheduleScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.assignment_late_outlined,
                                iconBg: _dangerSoft,
                                iconColor: _danger,
                                value: '$perluGuru',
                                valueColor: _danger,
                                label: 'Perlu Guru',
                                accentColor: _danger,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const ReplacementSearchScreen(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'Aksi Cepat',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.person_add_alt_1_rounded,
                                title: 'Kelola Guru',
                                subtitle: 'Data & Kehadiran',
                                highlighted: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const AdminTeachersScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.edit_calendar_rounded,
                                title: 'Kelola Jadwal',
                                subtitle: 'Roster & Jam',
                                highlighted: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ScheduleScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.person_search_rounded,
                                title: 'Cari Pengganti',
                                subtitle: 'Piket Prioritas',
                                highlighted: true,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const ReplacementSearchScreen(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Progress Piket Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _softBlue,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _softBlueBorder),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 20,
                                backgroundColor: _success,
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Penugasan Piket Pagi Berjalan',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    Text(
                                      '$coverage% kelas telah terisi guru pengganti',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$coverage%',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: _success,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        Row(
                          children: [
                            const Text(
                              'Perubahan Jadwal Terbaru',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _softBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${replacements.length} Masuk',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _deepBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        ...replacements.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ReplacementCard(item: item),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final Color valueColor;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.valueColor,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AdminDashboardScreen._cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 19),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AdminDashboardScreen._muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool highlighted;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 120,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          gradient: highlighted
              ? const LinearGradient(
                  colors: [
                    AdminDashboardScreen._deepBlue,
                    AdminDashboardScreen._primaryBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: highlighted ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: highlighted
              ? null
              : Border.all(color: AdminDashboardScreen._cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: highlighted
                  ? const Color(0x33FFFFFF)
                  : AdminDashboardScreen._softBlue,
              child: Icon(
                icon,
                color: highlighted
                    ? Colors.white
                    : AdminDashboardScreen._primaryBlue,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: highlighted ? Colors.white : AdminDashboardScreen._navy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: highlighted
                    ? const Color(0xFFDCE6FF)
                    : AdminDashboardScreen._muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplacementCard extends StatelessWidget {
  final Penugasan item;

  const _ReplacementCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final accepted = item.status == 'diterima';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminDashboardScreen._cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AdminDashboardScreen._softBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.jam,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AdminDashboardScreen._deepBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.kelas,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AdminDashboardScreen._navy,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accepted
                      ? AdminDashboardScreen._successSoft
                      : AdminDashboardScreen._softBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  accepted ? 'Diterima' : 'Menunggu Pengganti',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accepted
                        ? AdminDashboardScreen._success
                        : AdminDashboardScreen._deepBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.guruAsliNama,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AdminDashboardScreen._navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${item.mataPelajaran} • ${item.tanggal}',
            style: const TextStyle(
              fontSize: 12,
              color: AdminDashboardScreen._muted,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              accepted && item.guruPenggantiNama.isNotEmpty
                  ? 'Pengganti: ${item.guruPenggantiNama} (Siap Masuk)'
                  : 'Belum ada guru piket ditugaskan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: accepted
                    ? AdminDashboardScreen._success
                    : AdminDashboardScreen._danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
