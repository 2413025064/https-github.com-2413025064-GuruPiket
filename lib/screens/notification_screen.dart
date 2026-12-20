import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helper.dart';
import 'replacement_detail_screen.dart';
import 'replacement_search_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'Semua';

  static const _filters = [
    {'label': 'Semua', 'value': 'Semua'},
    {'label': 'Penugasan', 'value': 'penugasan'},
    {'label': 'Perubahan Jadwal', 'value': 'perubahan_jadwal'},
    {'label': 'Sistem', 'value': 'sistem'},
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final unreadCount = store.unreadNotificationCount;

    final filtered = store.notifications.where((n) {
      if (_selectedFilter == 'Semua') return true;
      return n.type == _selectedFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () => store.markAllNotificationsRead(),
              child: const Text(
                'Tandai Dibaca',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner status sinkronisasi realtime
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.softBlueBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sinkronisasi GuruPiket Real-time Aktif',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$unreadCount belum dibaca • ${DateHelper.formatTanggalLengkap()}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Filter pills
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final active = _selectedFilter == f['value'];
                return ChoiceChip(
                  label: Text(f['label']!),
                  selected: active,
                  onSelected: (_) =>
                      setState(() => _selectedFilter = f['value']!),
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
          const SizedBox(height: 14),

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Column(
                children: [
                  Icon(Icons.mark_email_read_outlined,
                      size: 40, color: AppTheme.muted),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada notifikasi pada kategori ini.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((n) => _buildNotificationCard(context, store, n)),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    AppStore store,
    AppNotification n,
  ) {
    IconData icon;
    Color iconBg;
    Color iconColor;

    switch (n.type) {
      case 'penugasan':
        icon = Icons.assignment_ind_rounded;
        iconBg = AppTheme.warningSoft;
        iconColor = AppTheme.warning;
        break;
      case 'perubahan_jadwal':
        icon = Icons.event_repeat_rounded;
        iconBg = AppTheme.successSoft;
        iconColor = AppTheme.success;
        break;
      default:
        icon = Icons.info_outline_rounded;
        iconBg = AppTheme.softBlue;
        iconColor = AppTheme.primaryBlue;
    }

    final timeLabel = n.createdAt != null
        ? DateHelper.waktuRelatif(n.createdAt!)
        : 'Baru saja';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: n.isRead ? AppTheme.surface : const Color(0xFFF3F7FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: n.isRead ? AppTheme.cardBorder : AppTheme.softBlueBorder,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => store.markNotificationRead(n.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.message,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppTheme.bodyText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          timeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.muted,
                          ),
                        ),
                        const Spacer(),
                        if (n.type == 'penugasan' ||
                            n.type == 'perubahan_jadwal')
                          TextButton(
                            onPressed: () {
                              store.markNotificationRead(n.id);
                              if (store.replacements.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReplacementDetailScreen(
                                      requestId: store.replacements.first.id,
                                    ),
                                  ),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const ReplacementSearchScreen(),
                                  ),
                                );
                              }
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Buka Detail →',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
