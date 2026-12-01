import 'package:flutter/widgets.dart';

class FadePageRoute<T> extends PageRouteBuilder<T> {
  FadePageRoute({required WidgetBuilder builder})
      : super(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 320),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const curve = Cubic(0.32, 0.72, 0.0, 1.0);
            final incoming = Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).chain(CurveTween(curve: curve));
            final outgoing = Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.25, 0.0),
            ).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: secondaryAnimation.drive(outgoing),
              child: SlideTransition(
                position: animation.drive(incoming),
                child: child,
              ),
            );
          },
        );
}
