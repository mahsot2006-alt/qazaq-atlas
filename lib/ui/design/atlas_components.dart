import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../atlas_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtlasSpacing.md),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? theme.cardTheme.color,
      elevation: 1,
      shadowColor: theme.colorScheme.shadow.withValues(alpha: .12),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadii.lg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// A bounded surface for controls floating directly over cartography.
class AtlasGlassPanel extends StatelessWidget {
  const AtlasGlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = AtlasRadii.lg,
    this.blur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final corners = BorderRadius.circular(radius);
    final translucent = blur && !MediaQuery.highContrastOf(context);
    final panel = Material(
      color: scheme.surface.withValues(alpha: translucent ? .90 : 1),
      shape: RoundedRectangleBorder(
        borderRadius: corners,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: .14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: translucent
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                child: panel,
              )
            : panel,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
    if (trailing == null) return heading;
    return Row(
      children: [
        Expanded(child: heading),
        const SizedBox(width: AtlasSpacing.sm),
        trailing!,
      ],
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    if (icon == null) return FilledButton(onPressed: onPressed, child: text);
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: text,
    );
  }
}

/// A mirrored ram's-horn ornament, sized like an icon.
class AtlasOrnament extends StatelessWidget {
  const AtlasOrnament({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _HornPainter(color ?? Theme.of(context).colorScheme.secondary),
    ),
  );
}

class _HornPainter extends CustomPainter {
  const _HornPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final horn = Path()
      ..moveTo(12, 20)
      ..cubicTo(12, 15, 10, 12, 6, 12)
      ..cubicTo(.7, 12, 1.8, 4, 6.1, 4.5)
      ..cubicTo(9.5, 4.9, 8.9, 8.8, 6.5, 8.5);
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(horn, pen);
    canvas.translate(24, 0);
    canvas.scale(-1, 1);
    canvas.drawPath(horn, pen);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HornPainter oldDelegate) => color != oldDelegate.color;
}
