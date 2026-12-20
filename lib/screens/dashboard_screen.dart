import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helper.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'replacement_detail_screen.dart';
import 'replacement_search_screen.dart';
import 'schedule_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAssignments;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  const DashboardScreen({
    super.key,
    this.onOpenSchedule,
    this.onOpenAssignments,
    this.onOpenNotifications,
    this.onOpenProfile,
  });

  void _openSchedule(BuildContext context) {
    if (onOpenSchedule != null) {
      onOpenSchedule!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScheduleScreen()),
    );
  }

  void _openAssignments(BuildContext context) {
    if (onOpenAssignments != null) {
      onOpenAssignments!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReplacementSearchScreen()),
    );
  }

  void _openNotifications(BuildContext context) {
    if (onOpenNotifications != null) {
      onOpenNotifications!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationScreen()),
    );
  }

  void _openProfile(BuildContext context) {
    if (onOpenProfile != null) {
      onOpenProfile!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final user = store.currentUser;
    final userEmail = (user?.email ?? '').toLowerCase();
    final userName = (user?.nama ?? '').isEmpty ? 'Guru' : user!.nama;
    final hariAktif = DateHelper.hariKerjaAktif();

    // Cocokkan akun login dengan data guru di AppStore
    final teacherIdx = store.teachers.indexWhere(
      (g) => g.email.toLowerCase() == userEmail,
    );
    final Guru? myTeacher =
        teacherIdx != -1 ? store.teachers[teacherIdx] : null;

    // Jadwal pribadi hari aktif (fallback ke semua jadwal hari aktif jika belum terdaftar)
    final personalSchedules = store.schedules.where((j) {
      if (j.hari != hariAktif) return false;
      if (myTeacher != null) return j.guruId == myTeacher.id;
      return true;
    }).toList();

    final todaySchedules = personalSchedules.isNotEmpty
        ? personalSchedules
        : store.schedules.where((j) => j.hari == hariAktif).toList();

    // Penugasan piket yang ditujukan ke guru ini (atau yang menunggu)
    final myReplacements = store.replacements.where((p) {
      if (myTeacher != null) return p.guruPenggantiId == myTeacher.id;
      return true;
    }).toList();

    final pendingList = myReplacements
        .where((p) => p.status == 'menunggu')
        .toList();
    final Penugasan? urgentTask = pendingList.isNotEmpty
        ? pendingList.first
        : (store.replacements.any((p) => p.status == 'menunggu')
            ? store.replacements.firstWhere((p) => p.status == 'menunggu')
            : null);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // Header sapaan realtime
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateHelper.greeting()},',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateHelper.formatTanggalLengkap()} • ${myTeacher?.mataPelajaran ?? 'SMAN 1 Teladan'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () => _openNotifications(context),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.surface,
                        side: const BorderSide(color: AppTheme.cardBorder),
                      ),
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppTheme.navy,
                      ),
                    ),
                    if (store.unreadNotificationCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppTheme.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Kartu Penugasan Mendesak
            if (urgentTask != null) ...[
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'PENUGASAN PIKET MENUNGGU',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          urgentTask.jam,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${urgentTask.mataPelajaran} • Kelas ${urgentTask.kelas}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Menggantikan ${urgentTask.guruAsliNama} (${urgentTask.tanggal})',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReplacementDetailScreen(
                              requestId: urgentTask.id,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryBlue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 11),
                      ),
                      child: const Text('Lihat Detail & Tanggapi →'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 2 KPI Cards
            Row(
              children: [
                Expanded(
                  child: _kpiCard(
                    icon: Icons.calendar_month_rounded,
                    iconBg: AppTheme.softBlue,
                    iconColor: AppTheme.primaryBlue,
                    value: '${todaySchedules.length} Sesi',
                    label: 'Jadwal $hariAktif',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _kpiCard(
                    icon: Icons.assignment_turned_in_rounded,
                    iconBg: AppTheme.warningSoft,
                    iconColor: AppTheme.warning,
                    value: '${myReplacements.length} Tugas',
                    label: 'Penugasan Piket',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Akses Cepat
            const Text(
              'Akses Cepat',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _quickAction(
                  icon: Icons.schedule_rounded,
                  label: 'Jadwal',
                  onTap: () => _openSchedule(context),
                ),
                const SizedBox(width: 10),
                _quickAction(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Pengganti',
                  onTap: () => _openAssignments(context),
                ),
                const SizedBox(width: 10),
                _quickAction(
                  icon: Icons.notifications_rounded,
                  label: 'Notifikasi',
                  onTap: () => _openNotifications(context),
                ),
                const SizedBox(width: 10),
                _quickAction(
                  icon: Icons.person_rounded,
                  label: 'Profil',
                  onTap: () => _openProfile(context),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Jadwal Mengajar Hari Aktif
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal Mengajar ($hariAktif)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                TextButton(
                  onPressed: () => _openSchedule(context),
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (todaySchedules.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: const Center(
                  child: Text(
                    'Tidak ada jadwal mengajar pada hari ini.',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                ),
              )
            else
              ...todaySchedules.map((j) => _scheduleCard(j)),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11.5, color: AppTheme.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: AppTheme.primaryBlue),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scheduleCard(Jadwal j) {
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  j.jamMulai,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                Text(
                  j.jamSelesai,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.mataPelajaran,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Kelas ${j.kelas} • ${j.guruNama}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}