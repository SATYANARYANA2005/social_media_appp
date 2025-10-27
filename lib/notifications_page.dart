import 'dart:async';
import 'package:flutter/material.dart';
import 'package:faker/faker.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../app_constant.dart';
import '../data_models.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final List<Map<String, dynamic>> _notifications = [];
  Timer? _timer;
  final Faker _faker = Faker();

  @override
  void initState() {
    super.initState();
    _generateInitialNotifications();
    _startNotificationTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateInitialNotifications() {
    for (int i = 0; i < 5; i++) {
      _addRandomNotification(isInitial: true);
    }
  }

  void _startNotificationTimer() {
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _addRandomNotification();
    });
  }

  void _addRandomNotification({bool isInitial = false}) {
    if (!mounted) return;

    final user = User(
      id: _faker.guid.guid(),
      username: _faker.internet.userName(),
      email: _faker.internet.email(),
      avatarUrl: 'https://i.pravatar.cc/150?u=${_faker.guid.guid()}',
      followerIds: [],
      followingIds: [],
    );

    final notificationTypes = [
      'started following you.',
      'liked your post.',
      'commented: "${_faker.lorem.sentence()}"',
      'mentioned you in a story.',
    ];
    final type = notificationTypes[_faker.randomGenerator.integer(notificationTypes.length)];

    final time = isInitial
        ? DateTime.now().subtract(Duration(minutes: _faker.randomGenerator.integer(60, min: 5)))
        : DateTime.now();

    setState(() {
      _notifications.insert(0, {
        'user': user,
        'message': type,
        'time': time,
        'read': isInitial,
      });
      _notifications.sort((a, b) => b['time'].compareTo(a['time']));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none_rounded, size: 80, color: AppConstant.TEXT_SECONDARY.withOpacity(0.5)),
                  const SizedBox(height: AppConstant.PADDING_MEDIUM),
                  Text(
                    'No New Notifications',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppConstant.TEXT_SECONDARY),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                final User user = notification['user'];
                final String message = notification['message'];
                final DateTime time = notification['time'];
                final bool read = notification['read'];

                return Dismissible(
                  key: Key(notification['time'].toIso8601String() + user.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) {
                    setState(() {
                      _notifications.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification dismissed')),
                    );
                  },
                  background: Container(
                    color: AppConstant.ERROR_COLOR,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Container(
                    color: read ? Colors.transparent : Theme.of(context).colorScheme.primary.withOpacity(0.05),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user.avatarImage,
                      ),
                      title: RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: [
                            TextSpan(
                              text: user.username,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: ' $message'),
                          ],
                        ),
                      ),
                      subtitle: Text(
                        timeago.format(time),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstant.TEXT_SECONDARY),
                      ),
                      onTap: () {
                        setState(() {
                          notification['read'] = true;
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}