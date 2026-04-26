import 'package:event_manager/firebase_options.dart';
import 'package:event_manager/pages/demo_page.dart';
import 'package:event_manager/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Manager',
      theme: AppTheme.lightTheme,
      home: const DemoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

