import 'package:flutter/material.dart';
import 'package:phum_kasikors/core/theme/app_design.dart';

export 'package:phum_kasikors/core/theme/app_design.dart';

/// Custom App Bar for Phum Kasikor
class PKAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final PreferredSizeWidget? bottom;

  const PKAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = false,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.showBackButton = true,
    this.onBackPressed,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? PKDesign.surface;
    final fgColor = foregroundColor ?? PKDesign.textPrimary;

    return AppBar(
      title:
          titleWidget ??
          (title != null
              ? Text(
                  title!,
                  style: PKDesign.headlineSmall.copyWith(color: fgColor),
                )
              : null),
      centerTitle: centerTitle,
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      elevation: elevation,
      surfaceTintColor: Colors.transparent,
      leading:
          leading ??
          (showBackButton && Navigator.canPop(context)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  onPressed: onBackPressed ?? () => Navigator.pop(context),
                )
              : null),
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}

/// Sliver App Bar with image header
class PKSliverAppBar extends StatelessWidget {
  final String? imageUrl;
  final double expandedHeight;
  final Widget? title;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? flexibleSpace;
  final Color? backgroundColor;
  final bool pinned;

  const PKSliverAppBar({
    super.key,
    this.imageUrl,
    this.expandedHeight = 300,
    this.title,
    this.actions,
    this.leading,
    this.flexibleSpace,
    this.backgroundColor,
    this.pinned = true,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: pinned,
      elevation: 0,
      backgroundColor: backgroundColor ?? PKDesign.primary,
      leading:
          leading ??
          Padding(
            padding: const EdgeInsets.all(10),
            child: _RoundButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
          ),
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        background:
            flexibleSpace ??
            Stack(
              fit: StackFit.expand,
              children: [
                if (imageUrl != null && imageUrl!.isNotEmpty)
                  Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _imagePlaceholder(),
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : _imagePlaceholder(loading: true),
                  )
                else
                  _imagePlaceholder(),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 120,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _imagePlaceholder({bool loading = false}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [PKDesign.primaryLight, PKDesign.surfaceMuted],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: PKDesign.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  size: 44,
                  color: PKDesign.primary,
                ),
              ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: PKDesign.textOnPrimary, size: 21),
        ),
      ),
    );
  }
}

/// Section Header with optional action
class PKSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;
  final MainAxisAlignment mainAxisAlignment;

  const PKSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.actionLabel,
    this.onAction,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAction =
        action ??
        (actionLabel != null && onAction != null
            ? TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: PKDesign.labelLarge.copyWith(color: PKDesign.primary),
                ),
              )
            : null);
    return Padding(
      padding: PKDesign.pagePadding,
      child: Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PKDesign.headlineSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: PKDesign.bodySmall),
                ],
              ],
            ),
          ),
          ?effectiveAction,
        ],
      ),
    );
  }
}

/// Section with header and children
class PKSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const PKSection({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          PKSectionHeader(title: title, subtitle: subtitle, action: action),
        Padding(
          padding: padding ?? PKDesign.pagePadding,
          child: Column(children: children),
        ),
      ],
    );
  }
}

/// Empty State Widget
class PKEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;
  final PKButtonKind actionKind;

  const PKEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.actionLabel,
    this.onAction,
    this.actionKind = PKButtonKind.primary,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAction =
        action ??
        (actionLabel != null && onAction != null
            ? PKButton(
                label: actionLabel!,
                onPressed: onAction,
                kind: actionKind,
              )
            : null);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: PKDesign.primaryLight,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(icon, size: 46, color: PKDesign.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: PKDesign.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: PKDesign.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (effectiveAction != null) ...[
              const SizedBox(height: 24),
              effectiveAction,
            ],
          ],
        ),
      ),
    );
  }
}

/// Error State Widget
class PKErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final IconData icon;

  const PKErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.icon = Icons.cloud_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: PKDesign.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 38, color: PKDesign.error),
            ),
            const SizedBox(height: 18),
            Text(
              'Could not load',
              style: PKDesign.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: PKDesign.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel ?? 'Try Again'),
                style: FilledButton.styleFrom(
                  backgroundColor: PKDesign.primary,
                  foregroundColor: PKDesign.textOnPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: PKDesign.buttonShape(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Loading State Widget
class PKLoadingState extends StatelessWidget {
  final String? message;
  final double size;

  const PKLoadingState({super.key, this.message, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: PKDesign.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: PKDesign.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Card Widget
class PKCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? background;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadows;
  final Border? border;
  final bool elevated;

  const PKCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.background,
    this.borderRadius,
    this.shadows,
    this.border,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? background;
    final decoration = elevated
        ? PKDesign.cardDecorationElevated(
            color: effectiveColor,
            radius: borderRadius?.topLeft.x ?? PKDesign.radiusLg,
          )
        : PKDesign.cardDecoration(
            color: effectiveColor,
            radius: borderRadius?.topLeft.x ?? PKDesign.radiusLg,
            shadows: shadows,
            border: border,
          );

    final card = Container(
      decoration: decoration,
      child: Padding(padding: padding ?? PKDesign.cardPadding, child: child),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(PKDesign.radiusLg),
        child: card,
      );
    }
    return card;
  }
}

/// Button Widget
class PKButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PKButtonKind kind;
  final bool isLoading;
  final bool loading;
  final bool isFullWidth;
  final IconData? leadingIcon;
  final IconData? icon;
  final IconData? trailingIcon;
  final double? width;
  final double height;

  const PKButton({
    super.key,
    required this.label,
    this.onPressed,
    this.kind = PKButtonKind.primary,
    this.isLoading = false,
    this.loading = false,
    this.isFullWidth = false,
    this.leadingIcon,
    this.icon,
    this.trailingIcon,
    this.width,
    this.height = PKDesign.buttonHeight,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveLoading = isLoading || loading;
    final effectiveLeadingIcon = leadingIcon ?? icon;
    final child = effectiveLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: kind == PKButtonKind.primary || kind == PKButtonKind.danger
                  ? PKDesign.textOnPrimary
                  : PKDesign.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (effectiveLeadingIcon != null) ...[
                Icon(effectiveLeadingIcon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label, style: PKDesign.buttonText),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          );

    Widget button;

    switch (kind) {
      case PKButtonKind.primary:
        button = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: PKDesign.primary,
            foregroundColor: PKDesign.textOnPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: PKDesign.buttonShape(),
            minimumSize: Size(
              width ?? (isFullWidth ? double.infinity : 0),
              height,
            ),
          ),
          child: child,
        );
        break;
      case PKButtonKind.secondary:
        button = FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: PKDesign.primaryLight,
            foregroundColor: PKDesign.primary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: PKDesign.buttonShape(),
            minimumSize: Size(
              width ?? (isFullWidth ? double.infinity : 0),
              height,
            ),
          ),
          child: child,
        );
        break;
      case PKButtonKind.outline:
        button = OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: PKDesign.primary,
            side: BorderSide(color: PKDesign.primary, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: PKDesign.buttonShape(),
            minimumSize: Size(
              width ?? (isFullWidth ? double.infinity : 0),
              height,
            ),
          ),
          child: child,
        );
        break;
      case PKButtonKind.ghost:
        button = TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: PKDesign.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: PKDesign.buttonShape(),
            minimumSize: Size(
              width ?? (isFullWidth ? double.infinity : 0),
              height,
            ),
          ),
          child: child,
        );
        break;
      case PKButtonKind.danger:
        button = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: PKDesign.error,
            foregroundColor: PKDesign.textOnPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: PKDesign.buttonShape(),
            minimumSize: Size(
              width ?? (isFullWidth ? double.infinity : 0),
              height,
            ),
          ),
          child: child,
        );
        break;
    }

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

enum PKButtonKind { primary, secondary, outline, ghost, danger }

/// Type alias for backward compatibility
typedef PkButtonKind = PKButtonKind;

/// Icon Button
class PkIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final Color? color;
  final Color? backgroundColor;
  final Color? background;
  final double size;
  final double iconSize;
  final String? tooltip;

  const PkIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.onTap,
    this.color,
    this.backgroundColor,
    this.background,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = onPressed ?? onTap;
    final effectiveBackgroundColor =
        backgroundColor ?? background ?? PKDesign.surfaceMuted;
    return IconButton(
      icon: Icon(icon, color: color ?? PKDesign.textPrimary, size: iconSize),
      onPressed: effectiveOnPressed,
      style: IconButton.styleFrom(
        backgroundColor: effectiveBackgroundColor,
        fixedSize: Size(size, size),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PKDesign.radiusMd),
        ),
      ),
      tooltip: tooltip,
    );
  }
}

/// Quantity Stepper
class PKQuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String? label;

  const PKQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PkIconButton(
          icon: Icons.remove,
          onPressed: value > min ? () => onChanged(value - 1) : null,
          size: 36,
          iconSize: 18,
        ),
        SizedBox(
          width: 50,
          child: Center(
            child: Text(
              '$value',
              style: PKDesign.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        PkIconButton(
          icon: Icons.add,
          onPressed: value < max ? () => onChanged(value + 1) : null,
          size: 36,
          iconSize: 18,
        ),
      ],
    );
  }
}

/// Choice Chip
class PkChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const PkChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnSelected =
        onSelected ?? (onTap != null ? (_) => onTap!() : null);
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
          Text(label, style: PKDesign.labelSmall),
        ],
      ),
      selected: selected,
      onSelected: effectiveOnSelected,
      selectedColor: PKDesign.primaryLight,
      checkmarkColor: PKDesign.primary,
      labelStyle: TextStyle(
        color: selected ? PKDesign.primary : PKDesign.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(color: selected ? PKDesign.primary : PKDesign.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PKDesign.radiusRound),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}

/// Avatar Widget
class PKAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double radius;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const PKAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.radius = PKDesign.avatarMd / 2,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? PKDesign.primaryLight,
      ),
      child: ClipOval(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: radius * 2,
                height: radius * 2,
                errorBuilder: (_, _, _) => _initialsWidget(),
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
              )
            : _initialsWidget(),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: avatar,
      );
    }
    return avatar;
  }

  Widget _initialsWidget() {
    return Center(
      child: Text(
        initials ?? 'U',
        style: TextStyle(
          fontFamily: PKDesign.fontFamily,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
          color: PKDesign.primary,
        ),
      ),
    );
  }
}

/// Badge Widget
class PKBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;
  final double radius;
  final EdgeInsetsGeometry? padding;

  const PKBadge({
    super.key,
    required this.label,
    this.color,
    this.textColor,
    this.radius = PKDesign.radiusRound,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? PKDesign.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        label,
        style: PKDesign.labelSmall.copyWith(
          color: textColor ?? PKDesign.textOnPrimary,
          fontSize: 10,
        ),
      ),
    );
  }
}

/// Status Badge
class PKStatusBadge extends StatelessWidget {
  final String status;
  final PKStatusType type;

  const PKStatusBadge({
    super.key,
    required this.status,
    this.type = PKStatusType.order,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status.toLowerCase());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: config.background,
        borderRadius: BorderRadius.circular(PKDesign.radiusRound),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 12, color: config.foreground),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: PKDesign.labelSmall.copyWith(
              color: config.foreground,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status) {
      case 'pending':
        return _StatusConfig(
          label: 'Pending',
          background: PKDesign.warning.withValues(alpha: 0.12),
          foreground: PKDesign.warning,
          icon: Icons.schedule_rounded,
        );
      case 'confirmed':
        return _StatusConfig(
          label: 'Confirmed',
          background: PKDesign.info.withValues(alpha: 0.12),
          foreground: PKDesign.info,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'packed':
      case 'preparing':
        return _StatusConfig(
          label: 'Packed',
          background: PKDesign.primary.withValues(alpha: 0.12),
          foreground: PKDesign.primary,
          icon: Icons.inventory_2_outlined,
        );
      case 'out_for_delivery':
      case 'dispatched':
        return _StatusConfig(
          label: 'Out for Delivery',
          background: PKDesign.secondary.withValues(alpha: 0.12),
          foreground: PKDesign.secondary,
          icon: Icons.local_shipping_outlined,
        );
      case 'delivered':
      case 'completed':
        return _StatusConfig(
          label: 'Delivered',
          background: PKDesign.success.withValues(alpha: 0.12),
          foreground: PKDesign.success,
          icon: Icons.done_all_rounded,
        );
      case 'cancelled':
      case 'canceled':
        return _StatusConfig(
          label: 'Cancelled',
          background: PKDesign.error.withValues(alpha: 0.1),
          foreground: PKDesign.error,
          icon: Icons.cancel_outlined,
        );
      case 'active':
        return _StatusConfig(
          label: 'Active',
          background: PKDesign.success.withValues(alpha: 0.12),
          foreground: PKDesign.success,
          icon: Icons.check_circle_rounded,
        );
      case 'inactive':
        return _StatusConfig(
          label: 'Inactive',
          background: PKDesign.textHint.withValues(alpha: 0.12),
          foreground: PKDesign.textHint,
          icon: Icons.pause_circle_rounded,
        );
      default:
        return _StatusConfig(
          label: status,
          background: PKDesign.surfaceMuted,
          foreground: PKDesign.textSecondary,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

class _StatusConfig {
  final String label;
  final Color background;
  final Color foreground;
  final IconData icon;

  _StatusConfig({
    required this.label,
    required this.background,
    required this.foreground,
    required this.icon,
  });
}

enum PKStatusType { order, product, farm }

/// Price Widget
class PKPrice extends StatelessWidget {
  final double price;
  final String? unit;
  final TextStyle? priceStyle;
  final TextStyle? unitStyle;
  final bool showCurrencySymbol;
  final String currencySymbol;

  const PKPrice({
    super.key,
    required this.price,
    this.unit,
    this.priceStyle,
    this.unitStyle,
    this.showCurrencySymbol = true,
    this.currencySymbol = '\$',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (showCurrencySymbol)
          Text(
            currencySymbol,
            style:
                priceStyle ??
                PKDesign.headlineMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: PKDesign.primary,
                ),
          ),
        Text(
          price.toStringAsFixed(2),
          style:
              priceStyle ??
              PKDesign.headlineMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: PKDesign.primary,
              ),
        ),
        if (unit != null) ...[
          const SizedBox(width: 4),
          Text('/ $unit', style: unitStyle ?? PKDesign.bodySmall),
        ],
      ],
    );
  }
}

/// Rating Widget
class PKRating extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double size;
  final bool showCount;
  final Color? starColor;

  const PKRating({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 14,
    this.showCount = true,
    this.starColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size, color: starColor ?? PKDesign.star),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: PKDesign.labelMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        if (showCount && reviewCount != null) ...[
          const SizedBox(width: 4),
          Text('($reviewCount)', style: PKDesign.bodySmall),
        ],
      ],
    );
  }
}

/// Search Bar Widget
class PKSearchBar extends StatelessWidget {
  final String hint;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool readOnly;
  final Color? fillColor;
  final EdgeInsetsGeometry? padding;

  const PKSearchBar({
    super.key,
    required this.hint,
    this.onTap,
    this.onChanged,
    this.controller,
    this.leadingIcon,
    this.trailingIcon,
    this.readOnly = false,
    this.fillColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fillColor ?? PKDesign.surface,
      borderRadius: BorderRadius.circular(PKDesign.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PKDesign.radiusMd),
        child: Container(
          height: 50,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PKDesign.radiusMd),
            border: Border.all(color: PKDesign.border),
          ),
          child: Row(
            children: [
              leadingIcon ??
                  Icon(Icons.search_rounded, size: 20, color: PKDesign.primary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  onChanged: onChanged,
                  onTap: onTap,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: PKDesign.bodyMedium.copyWith(
                      color: PKDesign.textHint,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: PKDesign.bodyMedium,
                ),
              ),
              ?trailingIcon,
            ],
          ),
        ),
      ),
    );
  }
}

/// Text Field Widget
class PKTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final bool enabled;
  final int? maxLines;

  const PKTextField({
    super.key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.keyboardType,
    this.obscure = false,
    this.onChanged,
    this.validator,
    this.errorText,
    this.enabled = true,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PKDesign.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          onChanged: onChanged,
          validator: validator,
          enabled: enabled,
          maxLines: maxLines,
          style: PKDesign.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: PKDesign.bodyMedium.copyWith(color: PKDesign.textHint),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: PKDesign.primary, size: 22)
                : null,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: PKDesign.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
              borderSide: BorderSide(color: PKDesign.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
              borderSide: BorderSide(color: PKDesign.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
              borderSide: BorderSide(color: PKDesign.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
              borderSide: BorderSide(color: PKDesign.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PKDesign.radiusMd),
              borderSide: BorderSide(color: PKDesign.error, width: 1.5),
            ),
            errorText: errorText,
            errorStyle: PKDesign.caption.copyWith(color: PKDesign.error),
          ),
        ),
      ],
    );
  }
}

/// Product Card Widget
class PKProductCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? subtitle;
  final double price;
  final String? priceString;
  final String? unit;
  final String? farmName;
  final double? rating;
  final int? reviewCount;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;
  final bool showAddToCart;

  const PKProductCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    required this.price,
    this.priceString,
    this.unit,
    this.farmName,
    this.rating,
    this.reviewCount,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteToggle,
    this.onAddToCart,
    this.showAddToCart = true,
  });

  // Convenience constructor for string price
  PKProductCard.fromStringPrice({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    required String price,
    this.unit,
    this.farmName,
    this.rating,
    this.reviewCount,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteToggle,
    this.onAddToCart,
    this.showAddToCart = true,
  }) : price = double.tryParse(price.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0,
       priceString = price;

  @override
  Widget build(BuildContext context) {
    final displayPrice = priceString ?? '\$${price.toStringAsFixed(2)}';
    return PKCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(PKDesign.radiusLg),
                  ),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, _, _) => _imagePlaceholder(),
                        )
                      : _imagePlaceholder(),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: PkIconButton(
                  icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                  onPressed: onFavoriteToggle,
                  size: 32,
                  iconSize: 18,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  color: isFavorite ? PKDesign.error : PKDesign.textSecondary,
                ),
              ),
              if (onAddToCart != null && showAddToCart)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: PkIconButton(
                    icon: Icons.add_shopping_cart_rounded,
                    onPressed: onAddToCart,
                    size: 36,
                    iconSize: 20,
                    backgroundColor: PKDesign.primary,
                    color: PKDesign.textOnPrimary,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (farmName != null) ...[
                  Text(
                    farmName!,
                    style: PKDesign.caption.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  title,
                  style: PKDesign.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: PKDesign.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (rating != null) ...[
                      PKRating(
                        rating: rating!,
                        reviewCount: reviewCount,
                        size: 14,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        displayPrice,
                        style: PKDesign.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: PKDesign.primary,
                        ),
                      ),
                    ),
                    // Add to cart button is now in the image overlay
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: PKDesign.surfaceMuted,
      child: const Center(
        child: Icon(Icons.eco_rounded, size: 48, color: PKDesign.textHint),
      ),
    );
  }
}

/// Farm Card Widget
class PKFarmCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String? location;
  final String? description;
  final double? rating;
  final int? productCount;
  final VoidCallback? onTap;

  const PKFarmCard({
    super.key,
    required this.imageUrl,
    required this.name,
    this.location,
    this.description,
    this.rating,
    this.productCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PKCard(
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PKDesign.radiusMd),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 80,
                    height: 80,
                    color: PKDesign.surfaceMuted,
                    child: const Icon(
                      Icons.agriculture_rounded,
                      size: 32,
                      color: PKDesign.textHint,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: PKDesign.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (location != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: PKDesign.textHint,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location!,
                          style: PKDesign.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    style: PKDesign.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (rating != null || productCount != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (rating != null) ...[
                        PKRating(rating: rating!, size: 14),
                        const SizedBox(width: 12),
                      ],
                      if (productCount != null) ...[
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 14,
                          color: PKDesign.textHint,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '$productCount products',
                          style: PKDesign.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Category Card Widget
class PKCategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;

  const PKCategoryCard({
    super.key,
    required this.label,
    required this.icon,
    this.selected = false,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected ? (color ?? PKDesign.primary) : PKDesign.surface;
    final iconColor = selected
        ? PKDesign.textOnPrimary
        : (color ?? PKDesign.primary);
    final textColor = selected ? PKDesign.textOnPrimary : PKDesign.textPrimary;
    final borderColor = selected
        ? (color ?? PKDesign.primary)
        : PKDesign.border;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: PKDesign.fastAnimation,
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(PKDesign.radiusLg),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: iconColor),
            const SizedBox(height: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: PKDesign.labelSmall.copyWith(
                  color: textColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Promotional Banner Widget
class PKPromotionalBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final LinearGradient? gradient;
  final Decoration? background;
  final VoidCallback? onTap;
  final Widget? action;

  const PKPromotionalBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.gradient,
    this.background,
    this.onTap,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(PKDesign.radiusXl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PKDesign.radiusXl),
        child: Container(
          height: 170,
          clipBehavior: Clip.antiAlias,
          decoration:
              background ??
              BoxDecoration(
                borderRadius: BorderRadius.circular(PKDesign.radiusXl),
                gradient: gradient ?? PKDesign.primaryGradient,
              ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl != null && imageUrl!.isNotEmpty)
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.black87, Colors.black26],
                  ),
                ),
              ),
              Padding(
                padding: PKDesign.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: PKDesign.secondary,
                        borderRadius: BorderRadius.circular(
                          PKDesign.radiusRound,
                        ),
                      ),
                      child: Text(
                        'LOCAL & FRESH',
                        style: PKDesign.overline.copyWith(
                          color: PKDesign.textOnSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: PKDesign.displayMedium.copyWith(
                        color: PKDesign.textOnPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: PKDesign.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    if (action != null) ...[
                      const SizedBox(height: 12),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Divider Widget
class PKDivider extends StatelessWidget {
  final double height;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const PKDivider({super.key, this.height = 1, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Divider(height: height, color: color ?? PKDesign.divider),
    );
  }
}

/// Spacing Widgets
class PKGap extends StatelessWidget {
  final double height;
  final double width;

  const PKGap({super.key, this.height = 0, this.width = 0});

  const PKGap.horizontal(double width, {Key? key})
    : this(height: 0, width: width, key: key);
  const PKGap.vertical(double height, {Key? key})
    : this(height: height, width: 0, key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height, width: width);
  }
}

/// Safe Area Wrapper
class PKSafeArea extends StatelessWidget {
  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;
  final EdgeInsets? minimum;

  const PKSafeArea({
    super.key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.minimum,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      minimum: minimum ?? EdgeInsets.zero,
      child: child,
    );
  }
}

/// Bottom Sheet Helper
class PKBottomSheet {
  static void show(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = true,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: PKDesign.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: PKDesign.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Snackbar Helper
class PKSnackBar {
  static void show(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: PKDesign.bodyMedium.copyWith(color: PKDesign.textOnPrimary),
        ),
        backgroundColor: backgroundColor ?? PKDesign.primaryDark,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PKDesign.radiusMd),
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    show(context, message, backgroundColor: PKDesign.success);
  }

  static void showError(BuildContext context, String message) {
    show(context, message, backgroundColor: PKDesign.error);
  }

  static void showWarning(BuildContext context, String message) {
    show(context, message, backgroundColor: PKDesign.warning);
  }
}
