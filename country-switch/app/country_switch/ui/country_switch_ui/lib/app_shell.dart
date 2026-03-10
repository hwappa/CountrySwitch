import 'package:flutter/material.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Country Switch',
      theme: AppTheme.build(),
      home: const HomePage(),
    );
  }
}
