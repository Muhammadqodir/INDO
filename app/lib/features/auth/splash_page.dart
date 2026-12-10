import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/widgets.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoMark(),
            const SizedBox(height: 24),
            if (auth.offline) ...[
              Text(
                context.l.networkError,
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.muted),
              ),
              const SizedBox(height: 16),
              SizedBox(width: 200, child: AppButton(context.l.retry, onPressed: () => ref.read(authProvider.notifier).retry())),
            ] else
              const CircularProgressIndicator.adaptive(),
          ],
        ),
      ),
    );
  }
}

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: C.primary, borderRadius: BorderRadius.circular(size * 0.28)),
    child: Icon(LucideIcons.house, color: Colors.white, size: size * 0.53),
  );
}
