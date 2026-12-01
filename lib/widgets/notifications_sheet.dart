import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/report_enums.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';

void showCitizenNotificationsSheet(
  BuildContext context, {
  required ValueChanged<String> onOpenReport,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CitizenNotificationsSheet(onOpenReport: onOpenReport),
  );
}

class _CitizenNotificationsSheet extends StatelessWidget {
  const _CitizenNotificationsSheet({required this.onOpenReport});

  final ValueChanged<String> onOpenReport;
  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CitizenReportsProvider>();
    final items = provider.notifications;
    final unreadCount = provider.unreadNotificationsCount;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Notificaciones',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.slateDark,
                      ),
                    ),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$unreadCount nuevas',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (unreadCount > 0)
                      TextButton(
                        onPressed: provider.markAllNotificationsAsRead,
                        child: const Text(
                          'Marcar leídas',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.notifications_none,
                                size: 48,
                                color: AppTheme.slateMuted,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'No tienes notificaciones aún',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.slateDark,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Aquí aparecerán las actualizaciones de tus reportes viales.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.slateMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final colors = _notificationColors(item);
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              provider.markNotificationAsRead(item.id);
                              Navigator.of(context).pop();
                              onOpenReport(item.reportId);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: item.isRead
                                    ? const Color(0xFFF8FAFC)
                                    : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: item.isRead
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFFBFDBFE),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: colors.bg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      colors.icon,
                                      color: colors.fg,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: item.isRead
                                                      ? FontWeight.w700
                                                      : FontWeight.w800,
                                                  color: AppTheme.slateDark,
                                                ),
                                              ),
                                            ),
                                            if (!item.isRead)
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
                                          item.body,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppTheme.slateMedium,
                                            height: 1.35,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _dateFormat.format(item.timestamp),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.slateMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  ({Color bg, Color fg, IconData icon}) _notificationColors(
    CitizenNotificationItem item,
  ) {
    if (item.status == ReportStatus.reparado) {
      return (
        bg: const Color(0xFFDCFCE7),
        fg: const Color(0xFF15803D),
        icon: Icons.check_circle_outline,
      );
    }
    if (item.urgency == Urgency.alta) {
      return (
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFFB91C1C),
        icon: Icons.warning_amber_rounded,
      );
    }
    if (item.status == ReportStatus.enReparacion) {
      return (
        bg: const Color(0xFFFEF3C7),
        fg: const Color(0xFFB45309),
        icon: Icons.engineering_outlined,
      );
    }
    return (
      bg: const Color(0xFFE0E7FF),
      fg: const Color(0xFF1D4ED8),
      icon: Icons.notifications_outlined,
    );
  }
}
