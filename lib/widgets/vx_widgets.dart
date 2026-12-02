import 'package:flutter/cupertino.dart';
import '../theme/vx.dart';

/// White rounded box (iOS inset grouped card)
class VxBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const VxBox({super.key, required this.child, this.padding = EdgeInsets.zero});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: VX.card,
          borderRadius: BorderRadius.circular(VX.radius),
          boxShadow: VX.softShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}

/// Round grey icon badge
class VxBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color bg;
  final Color fg;
  const VxBadge(this.icon,
      {super.key,
      this.size = 40,
      this.bg = VX.bg,
      this.fg = VX.ink});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, size: size * 0.45, color: fg),
      );
}

/// List row with divider (use inside VxBox + Column)
class VxRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final String? trailing;
  final Color? trailingColor;
  final bool last;
  final VoidCallback? onTap;
  const VxRow(
      {super.key,
      required this.icon,
      required this.title,
      this.sub,
      this.trailing,
      this.trailingColor,
      this.last = false,
      this.onTap});
  @override
  Widget build(BuildContext context) => CupertinoButton(
        padding: EdgeInsets.zero,
        minSize: 0,
        onPressed: onTap == null
            ? null
            : () {
                VX.tap();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(children: [
            VxBadge(icon),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title, style: VX.bold),
                  if (sub != null) Text(sub!, style: VX.small),
                ])),
            if (trailing != null)
              Text(trailing!,
                  style: VX.bold.copyWith(color: trailingColor ?? VX.ink)),
          ]),
        ),
      );
}

/// Round quick-action button (Send / Request / Top Up / More)
class VxAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const VxAction(this.icon, this.label, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            VX.tap();
            onTap();
          },
          child: Column(children: [
            VxBadge(icon, size: 52),
            const SizedBox(height: 8),
            Text(label,
                style: VX.small.copyWith(
                    color: const Color(0xFF3A3A3C),
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      );
}
