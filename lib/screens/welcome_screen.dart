import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/mascot.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const seenKey = 'seen_welcome';

  Future<void> _markSeen(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenKey, true);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Stack(
          children: [
            // subtle background blobs (makes it feel designed)
            Positioned(
              top: -80,
              left: -60,
              child: _Blob(color: AppTheme.primary.withOpacity(0.22), size: 220),
            ),
            Positioned(
              bottom: -90,
              right: -60,
              child: _Blob(color: AppTheme.accent.withOpacity(0.18), size: 240),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome 👋',
                      style: Theme.of(context).textTheme.displayLarge),
                  const SizedBox(height: 10),
                  Text(
                    'Plan your day with cute, satisfying progress.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 24),

                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: const [
                        Mascot(mood: MascotMood.welcome, size: 230),
                        Positioned(
                          top: -6,
                          left: -12,
                          child: SpeechBubble(text: 'Welcome to ToDo!', maxWidth: 220),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Feature cards: makes the screen feel "finished"
                  Row(
                    children: const [
                      Expanded(
                        child: _FeatureCard(
                          icon: Icons.add_task_rounded,
                          title: 'Create',
                          subtitle: 'Add tasks fast',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _FeatureCard(
                          icon: Icons.lock_outline_rounded,
                          title: 'Block',
                          subtitle: 'Set dependencies',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _FeatureCard(
                          icon: Icons.search_rounded,
                          title: 'Search',
                          subtitle: 'Find instantly',
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _markSeen(context),
                      child: const Text('Start ✨'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      'Tip: Tap the status chip to cycle To-Do → In Progress → Done',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite.withOpacity(0.70), // less harsh than full white
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.textDark),
          const SizedBox(height: 6),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w900, color: AppTheme.textDark)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  height: 1.1,
                ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }
}