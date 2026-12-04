import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MobileContainer extends StatelessWidget {
  final Widget child;
  final bool showStatusBar;

  const MobileContainer({
    super.key,
    required this.child,
    this.showStatusBar = true,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width <= 500) {
      return SafeArea(
        top: false,
        bottom: true,
        child: child,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {

        // On desktop/tablet/web widescreen: render as an Android smartphone frame!
        return Container(
          color: const Color(0xFF0F172A), // Dark slate desk background
          child: Center(
            child: Container(
              width: 412,
              height: 890,
              margin: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(44),
                border: Border.all(
                  color: const Color(0xFF334155),
                  width: 10,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 36,
                    spreadRadius: 4,
                    offset: Offset(0, 18),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Column(
                  children: [
                    // Android Camera Punch-hole & Simulated Status Bar
                    if (showStatusBar) const _AndroidStatusBar(),
                    // Screen Body
                    Expanded(child: child),
                    // Android Gesture Navigation Bar pill
                    const _AndroidHomeIndicator(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AndroidStatusBar extends StatelessWidget {
  const _AndroidStatusBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '09:41',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFamily: 'sans-serif',
            ),
          ),
          // Camera punch-hole
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              shape: BoxShape.circle,
            ),
          ),
          const Row(
            children: [
              Icon(Icons.signal_cellular_alt, size: 14, color: AppColors.textPrimary),
              SizedBox(width: 4),
              Icon(Icons.wifi, size: 14, color: AppColors.textPrimary),
              SizedBox(width: 4),
              Icon(Icons.battery_full, size: 15, color: AppColors.textPrimary),
            ],
          ),
        ],
      ),
    );
  }
}

class _AndroidHomeIndicator extends StatelessWidget {
  const _AndroidHomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      width: double.infinity,
      color: AppColors.surface,
      alignment: Alignment.center,
      child: Container(
        width: 90,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFF94A3B8),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
