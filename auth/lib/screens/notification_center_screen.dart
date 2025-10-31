import 'package:flutter/material.dart';
import '../services/help_service.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final HelpService helpService = HelpService();
  final bool _isLoading = true;
  List<String> notifications = [];

  @override
  void initState() {
    super.initState();
    // fetchNotifications();
  }

  // Future<void> fetchNotifications() async {
  //   final user = Provider.of<UserProvider>(context, listen: false).user;
  //   final fetched = await helpService.getNotifications(
  //     context: context,
  //     token: user.token,
  //   );
  //   setState(() {
  //     notifications = fetched;
  //     _isLoading = false;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? const Center(child: Text('No notifications yet'))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) => ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(notifications[index]),
              ),
            ),
    );
  }
}
