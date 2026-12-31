import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../navigation/app_route_names.dart';

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({
    super.key,
    required this.initialize,
    this.minimumDisplayDuration = const Duration(milliseconds: 600),
  });

  final Future<String> Function() initialize;
  final Duration minimumDisplayDuration;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    var targetRoute = AppRouteNames.home;
    try {
      final results = await Future.wait<Object?>([
        widget.initialize(),
        Future<void>.delayed(widget.minimumDisplayDuration),
      ]);
      final resolved = results.first;
      if (resolved is String && resolved.isNotEmpty) {
        targetRoute = resolved;
      }
    } finally {
      if (mounted) {
        context.goNamed(targetRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.softGreen,
                    borderRadius: BorderRadius.circular(AppRadii.extraLarge),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.wb_sunny_rounded,
                    size: 44,
                    color: AppColors.green,
                    semanticLabel: 'Breakfast Habit Streak logo',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Breakfast Habit Streak',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.deepGreen,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Build morning healthy habits',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
