import 'package:material_ui/material_ui.dart';

import 'vr_palette.dart';

/// Translucent dark-glass container tuned for VR HUD overlays and settings panels.
class VrGlassCard extends StatelessWidget {
  const VrGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 16,
    this.borderColor = VrPalette.glassBorder,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? VrPalette.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Compact status pill with colored indicator dot for BLE, tracking, Cast, and presence HUDs.
class VrStatusBadge extends StatelessWidget {
  const VrStatusBadge({
    super.key,
    required this.label,
    this.active = false,
    this.activeColor = VrPalette.emerald,
    this.inactiveColor = VrPalette.textSecondary,
    this.icon,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tone = active ? activeColor : inactiveColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null)
              Icon(icon, size: 14, color: tone)
            else
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: tone,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive pill button tailored for 2D VR HUD controls and pairing bars.
class VrHudPill extends StatelessWidget {
  const VrHudPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.accent = VrPalette.cyanAccent,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: accent),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: VrPalette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
