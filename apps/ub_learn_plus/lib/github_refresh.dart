import 'package:flutter/material.dart';
import 'github_progress.dart';

/// Pulling down from the top of a primary screen synchronizes the progress store.
class GithubRefresh extends StatelessWidget {
  const GithubRefresh({super.key, required this.child, this.afterRefresh});
  final Widget child;
  final Future<void> Function()? afterRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: Theme.of(context).colorScheme.primary,
    onRefresh: () async {
      final sync = GithubProgressSync.instance;
      final success = await sync.syncNow();
      await afterRefresh?.call();
      if (!success && context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(
          sync.connected ? sync.status.value : 'Connect GitHub using the GitHub button on the home page.',
        )));
      }
    },
    child: child,
  );
}
