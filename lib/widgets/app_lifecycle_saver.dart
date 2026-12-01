import 'package:flutter/widgets.dart';

class AppLifecycleSaver extends StatefulWidget {
  final VoidCallback onPause;
  final Widget child;

  const AppLifecycleSaver({
    super.key,
    required this.onPause,
    required this.child,
  });

  @override
  State<AppLifecycleSaver> createState() => _AppLifecycleSaverState();
}

class _AppLifecycleSaverState extends State<AppLifecycleSaver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      widget.onPause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
