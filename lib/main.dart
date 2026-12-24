import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'data/datasources/remote/auth_service.dart';
import 'features/auth/views/login_screen.dart';
import 'features/tasks/views/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MiniJiraApp());
}

class MiniJiraApp extends StatelessWidget {
  final Widget? home;

  const MiniJiraApp({super.key, this.home});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Jira — Quản Lý Công Việc',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home:
          home ??
          StreamBuilder<User?>(
            stream: AuthService().authStateChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasData) {
                return const HomeScreen();
              }
              return const LoginScreen();
            },
          ),
    );
  }
}
