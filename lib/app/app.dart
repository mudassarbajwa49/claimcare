// lib/app/app.dart
import 'package:flutter/material.dart';
import 'theme.dart';
import 'routes.dart';

class ClaimCareApp extends StatelessWidget {
  const ClaimCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClaimCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.generateRoute,
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const _NotFoundScreen(),
      ),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          '404 — Screen not found',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
