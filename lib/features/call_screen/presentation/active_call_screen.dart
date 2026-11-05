import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/platform/call_state_model.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../recordings/viewmodel/recordings_viewmodel.dart';
import '../viewmodel/call_viewmodel.dart';

class ActiveCallScreen extends ConsumerWidget {
  const ActiveCallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(callViewModelProvider);
    final callNotifier = ref.read(callViewModelProvider.notifier);
    final recordingsNotifier = ref.read(recordingsViewModelProvider.notifier);

    // If call disconnected, return to main dialer
    if (callState.info.status == CallStatus.disconnected || callState.info.status == CallStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && context.canPop()) {
          context.pop();
        } else if (context.mounted) {
          context.go('/dialer');
        }
      });
    }

    final callerName = callState.contact?.displayName ??
        (callState.info.callerName.isNotEmpty ? callState.info.callerName : 'Anurag');

    final minutes = (callState.durationSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (callState.durationSeconds % 60).toString().padLeft(2, '0');
    final durationText = '$minutes:$seconds';

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Atmospheric blurred background
          Image.asset(
            'assets/images/default_wallpaper.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: NothingColors.black),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(color: Colors.black.withOpacity(0.72)),
          ),

          SafeArea(
            child: ResponsiveLayout(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Duration and Caller Name (Screen 5)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Column(
                      children: [
                        Text(
                          durationText,
                          style: NothingTypography.caption.copyWith(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          callerName,
                          style: NothingTypography.displayMedium.copyWith(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center Glowing Circular Portrait (Screen 5)
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.12),
                          blurRadius: 40,
                          spreadRadius: 8,
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white.withOpacity(0.35),
                        width: 2,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/anurag_portrait.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // In-Call Glass Controls Grid (Screen 5)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: Column(
                      children: [
                        // Row 1: Mute, Keypad, Speaker
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCallControl(
                              icon: callState.info.isMuted ? Icons.mic_off_rounded : Icons.mic_none_rounded,
                              label: 'Mute',
                              isActive: callState.info.isMuted,
                              onTap: callNotifier.toggleMute,
                            ),
                            _buildCallControl(
                              icon: Icons.dialpad_rounded,
                              label: 'Keypad',
                              isActive: callState.isDialpadVisible,
                              onTap: () => _showDtmfSheet(context, callNotifier),
                            ),
                            _buildCallControl(
                              icon: callState.info.isSpeaker ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                              label: 'Speaker',
                              isActive: callState.info.isSpeaker,
                              onTap: callNotifier.toggleSpeaker,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Row 2: Add call, Video call, Record
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCallControl(
                              icon: Icons.add_rounded,
                              label: 'Add call',
                              isActive: false,
                              onTap: () => context.push('/dialer'),
                            ),
                            _buildCallControl(
                              icon: Icons.videocam_outlined,
                              label: 'Video call',
                              isActive: false,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Carrier video calling initialized.')),
                                );
                              },
                            ),
                            _buildCallControl(
                              icon: Icons.radio_button_checked_rounded,
                              label: 'Record',
                              isActive: callState.isRecordingVoiceNote,
                              onTap: () async {
                                await recordingsNotifier.startRecordingNote(callerName, callState.info.number);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Recording call memo note...')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // More Options Trigger
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _showMoreOptionsSheet(context, callNotifier, recordingsNotifier, callerName),
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: NothingColors.surface.withOpacity(0.5),
                                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                                ),
                                child: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 24),
                              ),
                              const SizedBox(height: 4),
                              Text('More', style: NothingTypography.caption.copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom End Call Button (Pure White circle with black phone-down icon)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: GestureDetector(
                      onTap: () async {
                        await callNotifier.endCall();
                        if (context.mounted && context.canPop()) {
                          context.pop();
                        }
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.call_end_rounded,
                          color: NothingColors.black,
                          size: 34,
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

  Widget _buildCallControl({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? Colors.white.withOpacity(0.25) : NothingColors.surface.withOpacity(0.55),
              border: Border.all(
                color: isActive ? Colors.white.withOpacity(0.5) : Colors.white.withOpacity(0.12),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : NothingColors.textPrimary,
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: NothingTypography.caption.copyWith(
              fontSize: 11,
              color: isActive ? Colors.white : NothingColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showDtmfSheet(BuildContext context, CallViewModel callNotifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: NothingColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('KEYPAD', style: NothingTypography.dotMatrixHeader.copyWith(fontSize: 16)),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 14,
                children: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0', '#'].map((digit) {
                  return GlassButton(
                    isCircle: true,
                    onTap: () => callNotifier.sendDtmf(digit),
                    child: Text(digit, style: NothingTypography.keypadDigit.copyWith(fontSize: 24)),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMoreOptionsSheet(
    BuildContext context,
    CallViewModel callNotifier,
    RecordingsViewModel recNotifier,
    String callerName,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        final options = [
          {'icon': Icons.mic_none_rounded, 'label': 'Mute', 'action': () => callNotifier.toggleMute()},
          {'icon': Icons.radio_button_checked_rounded, 'label': 'Record', 'action': () => recNotifier.startRecordingNote(callerName, '')},
          {'icon': Icons.pause_rounded, 'label': 'Hold', 'action': () => callNotifier.toggleHold()},
          {'icon': Icons.add_rounded, 'label': 'Add call', 'action': () => context.push('/dialer')},
          {'icon': Icons.videocam_outlined, 'label': 'Video call', 'action': () {}},
          {'icon': Icons.note_alt_outlined, 'label': 'Note', 'action': () {}},
          {'icon': Icons.image_outlined, 'label': 'Change background', 'action': () => context.push('/studio/incoming')},
          {'icon': Icons.graphic_eq_rounded, 'label': 'Voice effects', 'action': () {}},
          {'icon': Icons.volume_up_rounded, 'label': 'Speaker', 'action': () => callNotifier.toggleSpeaker()},
          {'icon': Icons.dialpad_rounded, 'label': 'Keypad', 'action': () => _showDtmfSheet(context, callNotifier)},
          {'icon': Icons.badge_outlined, 'label': 'Contact card', 'action': () {}},
          {'icon': Icons.more_horiz_rounded, 'label': 'More', 'action': () {}},
        ];

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'More Options (In-Call)',
                style: NothingTypography.titleMedium.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                ),
                itemCount: options.length,
                itemBuilder: (context, i) {
                  final opt = options[i];
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      (opt['action'] as VoidCallback)();
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Icon(opt['icon'] as IconData, color: Colors.white, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          opt['label'] as String,
                          textAlign: TextAlign.center,
                          style: NothingTypography.caption.copyWith(fontSize: 10),
                          maxLines: 1,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
