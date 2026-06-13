import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/core/router/app_router.dart';

class CEKeepsApp extends ConsumerWidget {
  const CEKeepsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'CE Keeps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.materialTheme,
      routerConfig: routerProvider,
    );
  }
}
