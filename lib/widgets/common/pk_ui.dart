import 'package:flutter/material.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

/// Re-export commonly used widgets from pk_widgets.dart
export 'package:phum_kasikors/widgets/common/pk_widgets.dart'
    show PkIconButton, PkChoiceChip, PKButtonKind, PkButtonKind;

/// PkSectionHeader - compatibility wrapper for PKSectionHeader
class PkSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final MainAxisAlignment mainAxisAlignment;
  final Widget? action;

  const PkSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.action,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
  });

  @override
  Widget build(BuildContext context) {
    return PKSectionHeader(
      title: title,
      subtitle: subtitle,
      actionLabel: actionLabel,
      onAction: onAction,
      action: action,
    );
  }
}

/// PkEmptyState - compatibility wrapper for PKEmptyState
class PkEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? action;

  const PkEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.message,
    this.actionLabel,
    this.onAction,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return PKEmptyState(
      icon: icon,
      title: title,
      message: message ?? subtitle,
      actionLabel: actionLabel,
      onAction: onAction,
      action: action,
    );
  }
}

/// PkCard - compatibility wrapper for PKCard
class PkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? background;
  final BorderRadius? borderRadius;

  const PkCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.background,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return PKCard(
      padding: padding,
      onTap: onTap,
      color: color,
      background: background,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

/// PkSection - compatibility wrapper
class PkSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const PkSection({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return PKSection(
      title: title,
      subtitle: subtitle,
      action: action,
      padding: padding,
      children: children,
    );
  }
}
