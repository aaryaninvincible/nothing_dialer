import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LiquidGlassCallButton extends StatefulWidget {
  final VoidCallback onTap;
  final double size;

  const LiquidGlassCallButton({
    super.key,
    required this.onTap,
    this.size = 76,
  });

  @override
  State<LiquidGlassCallButton> createState() => _LiquidGlassCallButtonState();
}

class _LiquidGlassCallButtonState extends State<LiquidGlassCallButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.91).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    HapticFeedback.mediumImpact();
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
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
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
            boxShadow: [
              // Luminous ambient glass glow
              BoxShadow(
                color: Colors.white.withOpacity(0.16),
                blurRadius: 28,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
              // Base depth shadow
              BoxShadow(
                color: Colors.black.withOpacity(0.65),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
            // Specular glass rim border
            border: Border.all(
              color: Colors.white.withOpacity(0.48),
              width: 1.3,
            ),
            // Glass surface gradient with specular top highlight
            gradient: RadialGradient(
              center: const Alignment(-0.25, -0.35),
              radius: 0.95,
              colors: [
                Colors.white.withOpacity(0.32),
                const Color(0xFF24242A).withOpacity(0.92),
                const Color(0xFF0F0F12).withOpacity(0.96),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Upper specular reflection arc (liquid glass bubble effect)
                  Positioned(
                    top: 2,
                    left: 12,
                    right: 12,
                    height: widget.size * 0.38,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(widget.size, widget.size * 0.5),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.45),
                            Colors.white.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom subtle ambient rim reflection
                  Positioned(
                    bottom: 3,
                    left: 16,
                    right: 16,
                    height: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.white.withOpacity(0.20),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Crisp Phone Handset Glyph
                  const Icon(
                    Icons.call_rounded,
                    color: Colors.white,
                    size: 33,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
