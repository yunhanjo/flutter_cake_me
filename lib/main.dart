import 'package:flutter/material.dart';
import 'package:flutter_cake_me/app/main_scaffold.dart';
import 'package:flutter_cake_me/features/auth/presentation/views/splash.dart';
import 'package:flutter_cake_me/features/orders/presentation/views/order_add.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('ko_KR', null);

  // 로그인 세션 확인
  final auth = FirebaseAuth.instance;
  await FirebaseAuth.instance.signOut();

  //✅ 이미 로그인된 유저가 있다면 그대로 유지
  if (auth.currentUser == null) {
    try {
      // ✅ 익명 로그인 (이때 세션이 로컬에 저장됨)
      final userCredential = await auth.signInAnonymously();
      debugPrint('익명 로그인 성공: ${userCredential.user?.uid}');
    } catch (e) {
      debugPrint('익명 로그인 실패: $e');
    }
  } else {
    debugPrint('이미 로그인된 유저: ${auth.currentUser?.uid}');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cake, me!',
      theme: appTheme,
      home: const MainScaffold(),
      //home: const OrderAddPage(),
      //home: const SplashPage(),
    );
  }
}
