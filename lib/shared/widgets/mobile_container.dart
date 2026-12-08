import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

const double kDesktopBreakpoint = 800.0;

bool isDesktopLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

class MobileContainer extends StatelessWidget {
  final Widget child;
  final bool showStatusBar;
  final double maxWidth;
  final bool fullWidth;
  final bool useCardLayout;

  const MobileContainer({
    super.key,
    required this.child,
    this.showStatusBar = true,
    this.maxWidth = 960,
    this.fullWidth = false,
    this.useCardLayout = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isDesktopLayout(context)) {
      return SafeArea(
        top: false,
        bottom: true,
        child: child,
      );
    }

    if (fullWidth) {
      return child;
    }

    if (useCardLayout) {
      return ColoredBox(
        color: AppColors.background,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxCardHeight =
                math.max(320.0, math.min(constraints.maxHeight - 40, 740.0));
            return Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: maxWidth,
                  maxHeight: maxCardHeight,
                ),
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outline),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F0F172A),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: child,
                ),
              ),
            );
          },
        ),
      );
    }

    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: BoxDecoration(
            border: Border.symmetric(
              vertical: BorderSide(
                color: AppColors.outline.withValues(alpha: 0.6),
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
