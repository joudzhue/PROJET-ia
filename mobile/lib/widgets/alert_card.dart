import 'package:flutter/material.dart';

import '../models/alert_model.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import 'app_card.dart';
import 'status_badge.dart';

class AlertCard extends StatelessWidget {
  const AlertCard({
    required this.alert,
    required this.onMarkAsRead,
    required this.onDelete,
    required this.onOpen,
    super.key,
  });

  final AlertModel alert;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = alert.isCritical
        ? AppColors.critical
        : alert.severity.toUpperCase() == 'WARNING'
            ? AppColors.warning
            : AppColors.primary;

    return AppCard(
      borderColor: alert.isRead ? AppColors.border : accentColor,
      backgroundColor:
          alert.isRead ? AppColors.surface : accentColor.withValues(alpha: 0.05),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: accentColor),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        alert.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight:
                                  alert.isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (String value) {
                    if (value == 'read') {
                      onMarkAsRead();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<String>>[
                      if (!alert.isRead)
                        const PopupMenuItem<String>(
                          value: 'read',
                          child: Text('Marquer comme lu'),
                        ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Supprimer'),
                      ),
                    ];
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                StatusBadge(
                  label: alert.isRead ? 'Lu' : 'Non lu',
                  icon: alert.isRead
                      ? Icons.done_all_outlined
                      : Icons.mark_email_unread_outlined,
                  color: alert.isRead ? AppColors.textMuted : accentColor,
                ),
                StatusBadge(label: alert.severity, color: accentColor),
                StatusBadge(label: alert.type, icon: _icon),
                StatusBadge(
                  label: alert.farmName,
                  icon: Icons.agriculture_outlined,
                  color: AppColors.weather,
                ),
                if (alert.fieldName != null)
                  StatusBadge(
                    label: alert.fieldName!,
                    icon: Icons.grid_view_outlined,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new_outlined),
                label: const Text('Ouvrir'),
              ),
            ),
          ],
        ),
    );
  }

  IconData get _icon {
    if (alert.type.toUpperCase() == 'DIAGNOSIS') {
      return Icons.biotech_outlined;
    }

    if (alert.isCritical) {
      return Icons.warning_amber_outlined;
    }

    return Icons.notifications_active_outlined;
  }
}
