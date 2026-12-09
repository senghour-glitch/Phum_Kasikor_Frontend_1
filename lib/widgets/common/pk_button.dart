import 'package:flutter/material.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

/// Button Kind - re-export from pk_widgets.dart
export 'package:phum_kasikors/widgets/common/pk_widgets.dart'
    show PKButtonKind, PkButtonKind;

/// PkButton - compatibility wrapper for PKButton
class PkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final PKButtonKind kind;
  final bool isLoading;
  final bool loading;
  final bool isFullWidth;
  final IconData? icon;
  final IconData? trailingIcon;

  const PkButton({
    super.key,
    required this.label,
    this.onTap,
    this.kind = PKButtonKind.primary,
    this.isLoading = false,
    this.loading = false,
    this.isFullWidth = false,
    this.icon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return PKButton(
      label: label,
      onPressed: onTap,
      kind: kind,
      isLoading: isLoading || loading,
      isFullWidth: isFullWidth,
      leadingIcon: icon,
      trailingIcon: trailingIcon,
    );
  }
}
