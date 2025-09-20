import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/auth/presentation/views/splash.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko_KR', null);
  runApp(const CakeMeApp());
}

class CakeMeApp extends StatelessWidget {
  const CakeMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cake, me!',
      theme: appTheme,
      home: const SplashPage(),
    );
  }
}
