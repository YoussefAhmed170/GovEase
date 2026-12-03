import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../notifications_colors.dart';
import '../services/notification_service.dart';
import '../widgets/empty_notifications.dart';
import '../widgets/notification_card.dart';
import '../widgets/notifications_header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  List<NotificationModel> _items = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await _service.getMyNotifications();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _load();
  }

  Future<void> _markRead(NotificationModel notification) async {
    if (notification.isRead) return;
    setState(() {
      _items = [
        for (final n in _items)
          n.id == notification.id ? n.copyWith(isRead: true) : n,
      ];
    });
    try {
      await _service.markAsRead(notification.id);
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    final ids = _items.where((n) => !n.isRead).map((n) => n.id).toList();
    setState(() {
      _items = _items.map((n) => n.copyWith(isRead: true)).toList();
    });
    try {
      await _service.markAllAsRead(ids);
    } catch (_) {}
  }

  Widget _section(String label, List<NotificationModel> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: NotificationsColors.textLight,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: NotificationsColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: NotificationsColors.border),
          ),
          child: Column(
            children: [
              for (int i = 0; i < list.length; i++) ...[
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => _markRead(list[i]),
                    child: NotificationCard(notification: list[i]),
                  ),
                ),
                if (i < list.length - 1)
                  const Divider(height: 1, color: NotificationsColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _errorState() {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 56, left: 40, right: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: NotificationsColors.iconBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 28,
                color: NotificationsColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'تعذر تحميل الإشعارات',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: NotificationsColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _retry,
              child: const Text(
                'إعادة المحاولة',
                style: TextStyle(color: NotificationsColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: NotificationsColors.primary),
      );
    }
    if (_failed) return _errorState();
    if (_items.isEmpty) return const EmptyNotifications();

    final today = _items.where((n) => n.isToday).toList();
    final previous = _items.where((n) => !n.isToday).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (today.isNotEmpty) _section('اليوم', today),
          if (today.isNotEmpty && previous.isNotEmpty)
            const SizedBox(height: 24),
          if (previous.isNotEmpty) _section('سابقاً', previous),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.isRead).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: NotificationsColors.background,
        body: SafeArea(
          child: Column(
            children: [
              NotificationsHeader(
                unreadCount: unread,
                onMarkAllRead: _markAllRead,
              ),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
    );
  }
}
