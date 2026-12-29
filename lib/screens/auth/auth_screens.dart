import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Real Authentication Login Screen (`/login`) connected to XAMPP MySQL `users`.

part 'login_screen.dart';
part 'register_screen.dart';

class _AuthSegmentedSwitcher extends StatelessWidget {
  final bool isLoginActive;
  final VoidCallback onTapLogin;
  final VoidCallback onTapRegister;

  const _AuthSegmentedSwitcher({
    required this.isLoginActive,
    required this.onTapLogin,
    required this.onTapRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'Masuk',
              active: isLoginActive,
              onTap: onTapLogin,
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs),
          Expanded(
            child: _SegmentButton(
              label: 'Register',
              active: !isLoginActive,
              onTap: onTapRegister,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? TaniSewaColors.surfaceContainerLowest
          : Colors.transparent,
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: TaniSewaSpacing.gutterSm,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TaniSewaTextStyles.labelLg.copyWith(
              color: active
                  ? TaniSewaColors.primary
                  : TaniSewaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final TextStyle labelStyle;
  final Widget child;

  const _LabeledField({
    required this.label,
    required this.labelStyle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: TaniSewaSpacing.gutterXs),
        child,
      ],
    );
  }
}
