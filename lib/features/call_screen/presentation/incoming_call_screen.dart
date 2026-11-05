import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../viewmodel/call_viewmodel.dart';

class IncomingCallScreen extends ConsumerWidget {
  const IncomingCallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(callViewModelProvider);
    final callNotifier = ref.read(callViewModelProvider.notifier);
    final customSettings = ref.watch(customizationProvider);

    final contact = callState.contact;
    final callerName = contact != null && contact.displayName.isNotEmpty
        ? contact.displayName
        : (callState.info.callerName.isNotEmpty ? callState.info.callerName : 'Anurag');
    final phoneNumber = callState.info.number.isNotEmpty ? callState.info.number : '+91 98765 43210';

    final wallpaperPath = contact?.customWallpaperPath ?? customSettings.globalWallpaperPath;

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Wallpaper (Screen 4 mockup)
          if (wallpaperPath != null && File(wallpaperPath).existsSync())
            Image.file(File(wallpaperPath), fit: BoxFit.cover)
          else
            Image.asset(
              'assets/images/default_wallpaper.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: NothingColors.black),
            ),

          // Subtle Darkening Vignette
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.transparent,
                  Colors.black.withOpacity(0.65),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: ResponsiveLayout(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Caller Details matching Screen 4
                  Padding(
                    padding: const EdgeInsets.only(top: 40, left: 24, right: 24),
                    child: Column(
                      children: [
                        Text(
                          'Incoming call',
                          style: NothingTypography.caption.copyWith(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          callerName,
                          textAlign: TextAlign.center,
                          style: NothingTypography.displayMedium.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: NothingColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          phoneNumber,
                          style: NothingTypography.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 15,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Frosted Glass Action Card matching Screen 4
                  Padding(
                    padding: const EdgeInsets.only(bottom: 48, left: 28, right: 28),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(28, 12, 28, 20),
                      decoration: BoxDecoration(
                        color: NothingColors.surface.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(color: Colors.white.withOpacity(0.18)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(36),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Small Chevron up indicator
                              Icon(
                                Icons.keyboard_arrow_up_rounded,
                                color: Colors.white.withOpacity(0.6),
                                size: 24,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Decline Button (dark red circle)
                                  GestureDetector(
                                    onTap: () {
                                      callNotifier.endCall();
                                      if (context.canPop()) {
                                        context.pop();
                                      }
                                    },
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E1E),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.18),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.call_end_rounded,
                                        color: NothingColors.callRed,
                                        size: 32,
                                      ),
                                    ),
                                  ),

                                  // Answer Button (Pure white circle)
                                  GestureDetector(
                                    onTap: () {
                                      callNotifier.answer();
                                      context.go('/active_call');
                                    },
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.call_rounded,
                                        color: NothingColors.black,
                                        size: 32,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
