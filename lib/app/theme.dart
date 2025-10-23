import 'package:flutter/material.dart';

/// ====== Colors ======
const Peach = Color(0xFFFFF1D6); // 버튼 배경
const HintGray = Color.fromARGB(255, 244, 244, 244); // 입력창 배경
const TitleBeige = Color(0xFFF7EEDB); // 로고 카드 배경
const TextDark = Colors.black87;

/// ====== ThemeData (전역) ======
final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 248, 240, 228),
    primary: const Color.fromARGB(255, 248, 240, 228),
    onPrimary: TextDark,
  ),
  // 공통 TextField 스타일
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: HintGray,
    hintStyle: const TextStyle(color: Colors.black38),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
  // 공통 ElevatedButton 스타일
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 250, 224, 246),
      foregroundColor: TextDark,
      elevation: 0,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  // 공통 OutlinedButton 스타일
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: BorderSide(color: Colors.brown.shade100),
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      foregroundColor: TextDark,
    ),
  ),
);

/// ====== Reusable UI bits (선택적으로 사용) ======
class AppTitle extends StatelessWidget {
  const AppTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Colors.brown.shade200,
          letterSpacing: .2,
        ),
      ),
    );
  }
}

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({super.key, this.hintText = '비밀번호'});
  final String hintText;
  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: _obscure,
      decoration: InputDecoration(
        hintText: widget.hintText,
        suffixIcon: IconButton(
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

/// 일반 텍스트필드
class AppTextField extends StatelessWidget {
  const AppTextField({super.key, required this.hint, this.keyboardType});
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: keyboardType,
      decoration: InputDecoration(hintText: hint),
    );
  }
}
