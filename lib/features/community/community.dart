import 'package:flutter/material.dart';
//import 'app/main_scaffold.dart';
//import 'core/theme.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('커뮤니티')),
      body: const Center(child: Text('커뮤니티 화면')),
    );
  }
}
