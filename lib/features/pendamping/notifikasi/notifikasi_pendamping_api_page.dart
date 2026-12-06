
import 'package:flutter/material.dart';

import '../../../models/notification_model.dart';
import '../../../services/notification_service.dart';

class NotifikasiPendampingApiPage extends StatefulWidget {
  final Future<String?> Function() tokenLoader;
  final void Function(NotificationModel notification)?
      onOpenNotification;

  const NotifikasiPendampingApiPage({
    super.key,
    required this.tokenLoader,
    this.onOpenNotification,
  });

  @override
  State<NotifikasiPendampingApiPage> createState() =>
      _NotifikasiPendampingApiPageState();
}

class _NotifikasiPendampingApiPageState
    extends State<NotifikasiPendampingApiPage> {
  final NotificationService service = NotificationService();

  List<NotificationModel> notifications = [];
  final Set<int> updatingIds = {};

  bool loading = true;
  bool loadingMore = false;
  String? error;

  int page = 1;
  int totalPages = 1;

  String? token;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final savedToken = await widget.tokenLoader();

      if (savedToken == null || savedToken.isEmpty) {
        throw Exception('Silakan login kembali.');
      }

      final result = await service.getNotifications(
        token: savedToken,
        page: 1,
      );

      if (!mounted) return;

      setState(() {
        token = savedToken;
        notifications = result.items;
        page = result.page;
        totalPages = result.totalPages;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  Future<void> loadMore() async {
    if (loadingMore || page >= totalPages) return;

    final currentToken = token;
    if (currentToken == null) return;

    setState(() => loadingMore = true);

    try {
      final result = await service.getNotifications(
        token: currentToken,
        page: page + 1,
      );

      if (!mounted) return;

      final existingIds =
          notifications.map((item) => item.id).toSet();

      setState(() {
        notifications = [
          ...notifications,
          ...result.items.where(
            (item) => !existingIds.contains(item.id),
          ),
        ];

        page = result.page;
        totalPages = result.totalPages;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat notifikasi tambahan: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loadingMore = false);
      }
    }
  }

  Future<void> toggleRead(
    NotificationModel notification,
  ) async {
    final currentToken = token;
    if (currentToken == null) return;

    if (updatingIds.contains(notification.id)) return;

    setState(() {
      updatingIds.add(notification.id);
    });

    try {
      final updated = notification.isRead
          ? await service.markAsUnread(
              token: currentToken,
              notificationId: notification.id,
            )
          : await service.markAsRead(
              token: currentToken,
              notificationId: notification.id,
            );

      if (!mounted) return;

      setState(() {
        notifications = notifications.map((item) {
          return item.id == updated.id
              ? updated
              : item;
        }).toList();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengubah status notifikasi: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingIds.remove(notification.id);
        });
      }
    }
  }

  String formatDate(DateTime date) {
    final local = date.toLocal();

    return '${local.day}/${local.month}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        notifications.where((item) => !item.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi Pendamping'),
        actions: [
          IconButton(
            tooltip: 'Refresh notifikasi',
            onPressed: loading ? null : loadNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: loadNotifications,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadNotifications,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        '$unreadCount belum dibaca '
                        'dari ${notifications.length} dimuat',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (notifications.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'Belum ada notifikasi.',
                            ),
                          ),
                        ),

                      ...notifications.map((notification) {
                        final unread = !notification.isRead;

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child: ListTile(
                            leading: Icon(
                              unread
                                  ? Icons.notifications_active
                                  : Icons.notifications_none,
                              color: unread
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                            title: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: unread
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 5),
                                Text(notification.body),
                                const SizedBox(height: 6),
                                Text(
                                  formatDate(
                                    notification.createdAt,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            
onTap: widget.onOpenNotification == null
    ? null
    : () async {
        if (!notification.isRead) {
          await toggleRead(notification);
        }

        if (!mounted) return;

        widget.onOpenNotification!(
          notification,
        );
      },

                            trailing: IconButton(
                              tooltip: unread
                                  ? 'Tandai sudah dibaca'
                                  : 'Tandai belum dibaca',
                              onPressed: updatingIds.contains(
                                notification.id,
                              )
                                  ? null
                                  : () => toggleRead(
                                        notification,
                                      ),
                              icon: Icon(
                                unread
                                    ? Icons.mark_email_read
                                    : Icons.mark_email_unread,
                              ),
                            ),
                          ),
                        );
                      }),

                      if (page < totalPages)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: ElevatedButton(
                            onPressed:
                                loadingMore ? null : loadMore,
                            child: Text(
                              loadingMore
                                  ? 'Memuat...'
                                  : 'Muat Lebih Banyak',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
