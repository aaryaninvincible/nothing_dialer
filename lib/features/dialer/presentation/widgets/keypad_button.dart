import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/nothing_colors.dart';
import '../../../../core/theme/nothing_typography.dart';

class KeypadButton extends StatefulWidget {
  final String digit;
  final String letters;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showLetters;
  final double size;

  const KeypadButton({
    super.key,
    required this.digit,
    required this.letters,
    required this.onTap,
    this.onLongPress,
    this.showLetters = true,
    this.size = 74,
  });

  @override
  State<KeypadButton> createState() => _KeypadButtonState();
}

class _KeypadButtonState extends State<KeypadButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isSpecialChar = widget.digit == '*' || widget.digit == '#';

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress != null
          ? () {
              HapticFeedback.mediumImpact();
              widget.onLongPress!();
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF141416).withOpacity(0.85),
            border: Border.all(
              color: Colors.white.withOpacity(0.11),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.09),
                Colors.white.withOpacity(0.01),
              ],
            ),
          ),
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.digit,
                      style: NothingTypography.keypadDigit.copyWith(
                        fontSize: isSpecialChar ? 32 : 29,
                        fontWeight: FontWeight.w400,
                        color: NothingColors.textPrimary,
                        height: 1.05,
                      ),
                    ),
                    if (widget.showLetters && widget.letters.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.letters,
                        style: NothingTypography.keypadLetters.copyWith(
                          fontSize: 9.5,
                          letterSpacing: 2.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.50),
                          height: 1.0,
                        ),
                      ),
                    ] else if (!isSpecialChar && widget.digit != '0') ...[
                      const SizedBox(height: 11),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
