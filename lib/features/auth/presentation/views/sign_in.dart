import 'package:flutter/material.dart';
import 'store_info.dart';
import 'package:flutter_cake_me/core/theme.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 200),
                _Title('Sign in'),
                const SizedBox(height: 8),
                const _TextField(hint: '전화번호'),
                const SizedBox(height: 12),
                const _TextField(hint: '사업자번호'),
                const SizedBox(height: 12),
                const _PasswordField(hint: '비밀번호'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    // TODO: 전화번호 인증 + 사업자번호 검증 후 이동
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StoreInfoPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Peach,
                    foregroundColor: Colors.black87,
                    minimumSize: const Size.fromHeight(48),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Peach),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({required this.hint});
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: hint == '전화번호' ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: HintGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({this.hint = '비밀번호'});
  final String hint;
  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: _obscure,
      decoration: InputDecoration(
        hintText: widget.hint,
        filled: true,
        fillColor: HintGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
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
