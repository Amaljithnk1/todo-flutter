import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';
import '../theme/app_theme.dart';

class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  static const _seenKey = 'seen_welcome';
  bool? _seen;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _seen = prefs.getBool(_seenKey) ?? false);

    if (_seen == false && mounted) {
      final started = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
      if (started == true) {
        setState(() => _seen = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_seen == null) {
      return const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }
    return const HomeScreen();
  }
}