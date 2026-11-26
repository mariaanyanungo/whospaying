import 'package:flutter/material.dart';
import '../constants.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.isLoading = false,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;
    final backgroundColor = widget.backgroundColor ?? AppColors.hotPink;
    final textColor = widget.textColor ?? AppColors.textLight;

    GestureTapDownCallback? onTapDownCallback;
    GestureTapUpCallback? onTapUpCallback;
    GestureTapCancelCallback? onTapCancelCallback;

    if (widget.onPressed != null && !widget.isLoading) {
      if (!disableAnimations) {
        onTapDownCallback = (TapDownDetails details) => _controller.forward();
        onTapUpCallback = (TapUpDetails details) {
          _controller.reverse();
          widget.onPressed?.call();
        };
        onTapCancelCallback = () => _controller.reverse();
      } else {
        onTapUpCallback = (TapUpDetails details) => widget.onPressed?.call();
      }
    }

    return GestureDetector(
      onTapDown: onTapDownCallback,
      onTapUp: onTapUpCallback,
      onTapCancel: onTapCancelCallback,
      child: ScaleTransition(
        scale: disableAnimations ? const AlwaysStoppedAnimation(1.0) : _scaleAnimation,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg,
            horizontal: AppSpacing.xxl,
          ),
          decoration: BoxDecoration(
            color: widget.onPressed != null && !widget.isLoading
                ? backgroundColor
                : Colors.grey,
            borderRadius: BorderRadius.circular(AppBorderRadius.xl),
            border: Border.all(
              color: AppColors.textDark,
              width: 3.0,
            ),
            boxShadow: widget.onPressed != null && !widget.isLoading
                ? [
                    BoxShadow(
                      color: backgroundColor.withValues(alpha: 0.6),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.textLight,
                      strokeWidth: 3,
                    ),
                  )
                : Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
