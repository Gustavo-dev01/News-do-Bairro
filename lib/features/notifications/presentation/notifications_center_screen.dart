import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../models/notification_item.dart';
import '../../../shared/widgets/mobile_container.dart';

class NotificationsCenterScreen extends StatefulWidget {
  final AppState appState;

  const NotificationsCenterScreen({super.key, required this.appState});

  @override
  State<NotificationsCenterScreen> createState() => _NotificationsCenterScreenState();
}

class _NotificationsCenterScreenState extends State<NotificationsCenterScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  IconData _getCategoryIcon(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.security:
        return Icons.security_rounded;
      case NotificationCategory.update:
        return Icons.update_rounded;
      case NotificationCategory.poll:
        return Icons.how_to_vote_rounded;
      case NotificationCategory.weather:
        return Icons.thunderstorm_rounded;
      case NotificationCategory.community:
        return Icons.campaign_rounded;
    }
  }

  Color _getCategoryColor(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.security:
        return AppColors.secondary;
      case NotificationCategory.update:
        return const Color(0xFFD97706);
      case NotificationCategory.poll:
        return AppColors.primary;
      case NotificationCategory.weather:
        return const Color(0xFF0284C7);
      case NotificationCategory.community:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = widget.appState.notifications;
    final hojeList = notifications.where((n) => n.section == 'Hoje').toList();
    final semanaList = notifications.where((n) => n.section != 'Hoje').toList();

    return MobileContainer(
      maxWidth: 820,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notificações',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
              Text(
                'Alertas e atualizações do bairro',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                widget.appState.markAllNotificationsAsRead();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Todas as notificações foram marcadas como lidas.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              child: const Text(
                'Marcar lidas',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: () {
          final entries = <Object>[
            if (hojeList.isNotEmpty) ...['HOJE', ...hojeList],
            if (semanaList.isNotEmpty) ...['ESTA SEMANA', ...semanaList],
          ];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              if (entry == 'HOJE') {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'HOJE',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                      Text(
                        '${hojeList.where((n) => !n.isRead).length} novas',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.secondary),
                      ),
                    ],
                  ),
                );
              }
              if (entry == 'ESTA SEMANA') {
                return Padding(
                  padding: EdgeInsets.only(top: hojeList.isNotEmpty ? 8 : 0, bottom: 10),
                  child: const Text(
                    'ESTA SEMANA',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                  ),
                );
              }
              return _buildNotificationCard(entry as NotificationItem);
            },
          );
        }(),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem item) {
    final catColor = _getCategoryColor(item.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: item.isRead ? Colors.white : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isRead ? AppColors.outline : catColor.withValues(alpha: 0.3),
          width: item.isRead ? 1 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          widget.appState.markNotificationAsRead(item.id);
          if (item.targetRoute != null) {
            context.push(item.targetRoute!);
          } else {
            _showNotificationDetailSheet(item);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_getCategoryIcon(item.category), color: catColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.badgeText,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: catColor),
                          ),
                        ),
                        Text(
                          item.timeAgo,
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.message,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                    ),
                  ],
                ),
              ),
              if (!item.isRead) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationDetailSheet(NotificationItem item) {
    final catColor = _getCategoryColor(item.category);
    final showContactsAction =
        item.category == NotificationCategory.weather || item.category == NotificationCategory.security;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_getCategoryIcon(item.category), color: catColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.badgeText,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: catColor),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.section} • ${item.timeAgo}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (showContactsAction) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: catColor.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: catColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.category == NotificationCategory.weather
                                ? 'Em caso de alagamentos, quedas de árvores ou emergência, acione a Defesa Civil (199).'
                                : 'Em situações suspeitas ou risco imediato, acione a Guarda Municipal (153) ou Polícia Militar (190).',
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (showContactsAction) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            context.push('/contatos');
                          },
                          icon: const Icon(Icons.phone_in_talk_outlined, size: 18),
                          label: const Text('Contatos Úteis'),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Fechar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
