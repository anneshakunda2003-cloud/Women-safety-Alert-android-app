import 'package:flutter/material.dart';
import 'package:auth/providers/user_provider.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_circle, size: 100, color: Colors.red),
              const SizedBox(height: 24),
              Text('Name: ${user.name}', style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              Text(
                'Email: ${user.email}',
                style: const TextStyle(fontSize: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
