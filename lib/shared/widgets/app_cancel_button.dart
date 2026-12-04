import 'package:flutter/material.dart';

class AppCancelButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;
  final double height;
  final double borderRadius;
  final Color borderColor;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const AppCancelButton({
    super.key,
    this.onPressed,
    this.label = 'Cancelar',
    this.fontSize = 13,
    this.fontWeight = FontWeight.w600,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.height = 38,
    this.borderRadius = 10,
    this.borderColor = const Color(0xFFCBD5E1),
    this.backgroundColor = const Color(0xFFF8FAFC),
    this.textColor = const Color(0xFF334155),
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor, width: 1.3),
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          padding: padding,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: fontSize + 2, color: textColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: textColor,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
