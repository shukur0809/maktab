import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:non/providers/auth_provider.dart';


class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.logout),
      tooltip: "Chiqish",
      onPressed: () {
        // Logikani chaqiramiz
        ref.read(authProvider.notifier).logout();
      },
    );
  }
}