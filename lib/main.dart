import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/add_edit_schedule_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/notification_history_screen.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
  runApp(const SchedulabApp());
}

class SchedulabApp extends StatelessWidget {
  const SchedulabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..loadAll(),
      child: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Schedulab',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(provider.themeKey),
            home: const MainNavigationScreen(),
            routes: {
              AddEditScheduleScreen.routeName: (_) =>
                  const AddEditScheduleScreen(),
              NotificationHistoryScreen.routeName: (_) =>
                  const NotificationHistoryScreen(),
            },
          );
        },
      ),
    );
  }
}
