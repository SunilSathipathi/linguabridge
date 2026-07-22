import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/features/settings/presentation/settings_screen.dart';

class ConversationScreen extends StatelessWidget {
  const ConversationScreen({super.key});

  static const String routeName = 'conversation';
  static const String routePath = '/conversation';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversation (W1-M0 Placeholder)'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.push(SettingsScreen.routePath),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'TODO(W1-M1): Implement split pane UI, widgets, and fake pipeline '
            'phase visuals according to docs.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
