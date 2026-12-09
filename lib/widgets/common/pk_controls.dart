import 'package:flutter/material.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

/// PkIconButton - compatibility wrapper for PkIconButton in pk_widgets.dart
class PkIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;
  final double? size;
  final double? iconSize;
  final Color? color;
  final Color? background;
  final Color? backgroundColor;
  final String? tooltip;

  const PkIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.onPressed,
    this.size,
    this.iconSize,
    this.color,
    this.background,
    this.backgroundColor,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return PkIconButton(
      icon: icon,
      onTap: onTap,
      onPressed: onPressed,
      size: size,
      iconSize: iconSize,
      color: color,
      background: background ?? backgroundColor,
      tooltip: tooltip,
    );
  }
}

/// PkQuantityStepper - compatibility wrapper
class PkQuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String? label;

  const PkQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return PKQuantityStepper(
      value: value,
      min: min,
      max: max,
      onChanged: onChanged,
      label: label,
    );
  }
}
