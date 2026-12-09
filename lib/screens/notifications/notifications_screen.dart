import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../models/app_notification.dart';
import '../../models/profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/common.dart';
import '../../widgets/sub_page.dart';

/// Notifications (bell on Home, or Profile > Notifications).
/// Top: on/off switch saved in the profile. Below: the list from the database.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ProfileService _service = ProfileService.instance;
  List<AppNotification> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await _service.fetchNotifications();
      setState(() => _items = items);
      await _service.markAllRead(); // opening the screen = reading them (removes the dot)
    } catch (_) {
      if (mounted) showMessage(context, 'Could not load notifications.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// "2 hours ago", "3 days ago"...
  String _timeAgo(DateTime date) {
    final Duration diff = DateTime.now().difference(date.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    return diff.inDays == 1 ? 'Yesterday' : '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      overline: 'Preferences',
      title: 'Notifications',
      body: Column(
        children: [
          _buildSwitch(),
          const SizedBox(height: 12),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildSwitch() {
    return ValueListenableBuilder<Profile?>(
      valueListenable: _service.profile,
      builder: (context, profile, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
          decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.notifications_active_outlined, size: 20, color: AppColors.gold),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Allow notifications', style: AppTextStyles.itemTitle),
                    SizedBox(height: 2),
                    Text('Trips, offers & tips', style: AppTextStyles.tiny),
                  ],
                ),
              ),
              Switch(
                value: profile?.notificationsEnabled ?? true,
                activeColor: AppColors.white,
                activeTrackColor: AppColors.gold,
                inactiveThumbColor: AppColors.white,
                inactiveTrackColor: AppColors.border,
                onChanged: (value) => _service.updateNotifications(value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) return const LoadingView();
    if (_items.isEmpty) {
      return const EmptyView(
        icon: Icons.notifications_none_rounded,
        title: 'All caught up',
        message: 'New notifications will appear here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: _items.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(10)),
                child: Icon(item.title.startsWith('Trip') ? Icons.map_outlined : Icons.auto_awesome,
                    size: 18, color: AppColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(item.title, style: AppTextStyles.itemTitle)),
                        if (!item.isRead)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item.body, style: AppTextStyles.small.copyWith(height: 1.4)),
                    const SizedBox(height: 6),
                    Text(_timeAgo(item.createdAt), style: AppTextStyles.tiny),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
