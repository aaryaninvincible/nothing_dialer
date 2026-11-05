import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../viewmodel/dialer_viewmodel.dart';
import 'widgets/keypad_button.dart';
import 'widgets/liquid_glass_call_button.dart';

class DialerScreen extends ConsumerWidget {
  const DialerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dialerState = ref.watch(dialerViewModelProvider);
    final dialerNotifier = ref.read(dialerViewModelProvider.notifier);
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.padding.bottom;

    // Height of FrostedNavBar (68) + its bottom margin (max(16, bottomInset)) + breathing room (16)
    final navClearance = 88.0 + (bottomInset > 0 ? bottomInset : 16.0);

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle Dark Smoky Glass Atmosphere (matches Nothing Dialer mockup)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: mediaQuery.size.height * 0.65,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, 0.4),
                    radius: 0.95,
                    colors: [
                      const Color(0xFF22222A).withOpacity(0.24),
                      const Color(0xFF14141A).withOpacity(0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: ResponsiveLayout(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Adapt spacing for smaller screens to ensure zero overflow
                  final isCompact = constraints.maxHeight < 720;
                  final keypadSpacing = isCompact ? 10.0 : 13.0;
                  final callBtnSpacing = isCompact ? 14.0 : 18.0;

                  return Column(
                    children: [
                      // Top phone number display & suggestions area
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // T9 Suggestions
                            if (dialerState.suggestions.isNotEmpty)
                              Container(
                                height: 76,
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: dialerState.suggestions.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final contact = dialerState.suggestions[index];
                                    return GlassContainer(
                                      borderRadius: 16,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      onTap: () {
                                        dialerNotifier.setNumber(contact.primaryPhone);
                                      },
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 17,
                                            backgroundColor: Colors.white.withOpacity(0.12),
                                            child: Text(
                                              contact.displayName.isNotEmpty
                                                  ? contact.displayName[0].toUpperCase()
                                                  : '?',
                                              style: NothingTypography.titleMedium.copyWith(
                                                fontSize: 13,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                contact.displayName,
                                                style: NothingTypography.bodyLarge.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                              Text(
                                                contact.primaryPhone,
                                                style: NothingTypography.caption.copyWith(
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),

                            // Number Input Display with Backspace button (Screen 3 of mockup)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      reverse: true,
                                      child: Text(
                                        dialerState.enteredNumber.isEmpty
                                            ? '+91 98765 43210'
                                            : dialerState.enteredNumber,
                                        textAlign: TextAlign.center,
                                        style: NothingTypography.displayLarge.copyWith(
                                          fontSize: dialerState.enteredNumber.length > 12 ? 26 : 30,
                                          letterSpacing: 1.6,
                                          color: dialerState.enteredNumber.isEmpty
                                              ? NothingColors.textMuted
                                              : NothingColors.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Sleek glass outline backspace button
                                  GestureDetector(
                                    onTap: dialerNotifier.backspace,
                                    onLongPress: dialerNotifier.clearAll,
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.22),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.backspace_outlined,
                                        color: NothingColors.textPrimary,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // SIM selector pill
                            if (dialerState.simCards.length > 1)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: dialerState.simCards.map((sim) {
                                    final slot = (sim['slotIndex'] as num?)?.toInt() ?? 0;
                                    final isSelected = dialerState.selectedSimSlot == slot;
                                    final name = sim['displayName'] as String? ?? 'SIM ${slot + 1}';
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: GlassButton(
                                        height: 30,
                                        borderRadius: 15,
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        backgroundColor: isSelected
                                            ? Colors.white.withOpacity(0.22)
                                            : NothingColors.surface,
                                        borderColor: isSelected
                                            ? Colors.white.withOpacity(0.35)
                                            : Colors.transparent,
                                        onTap: () => dialerNotifier.setSimSlot(slot),
                                        child: Text(
                                          name.toUpperCase(),
                                          style: NothingTypography.caption.copyWith(
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                            color: isSelected
                                                ? NothingColors.textPrimary
                                                : NothingColors.textMuted,
                                            fontSize: 9.5,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Keypad matrix
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildKeypadRow([
                              _buildKey('1', '', dialerNotifier),
                              _buildKey('2', 'ABC', dialerNotifier),
                              _buildKey('3', 'DEF', dialerNotifier),
                            ]),
                            SizedBox(height: keypadSpacing),
                            _buildKeypadRow([
                              _buildKey('4', 'GHI', dialerNotifier),
                              _buildKey('5', 'JKL', dialerNotifier),
                              _buildKey('6', 'MNO', dialerNotifier),
                            ]),
                            SizedBox(height: keypadSpacing),
                            _buildKeypadRow([
                              _buildKey('7', 'PQRS', dialerNotifier),
                              _buildKey('8', 'TUV', dialerNotifier),
                              _buildKey('9', 'WXYZ', dialerNotifier),
                            ]),
                            SizedBox(height: keypadSpacing),
                            _buildKeypadRow([
                              _buildKey('*', '', dialerNotifier),
                              _buildKey('0', '+', dialerNotifier,
                                  onLongPress: () => dialerNotifier.appendDigit('+')),
                              _buildKey('#', '', dialerNotifier),
                            ]),
                          ],
                        ),
                      ),

                      SizedBox(height: callBtnSpacing),

                      // Liquid Glass Spherical Call Button (Screen 3 of mockup)
                      Center(
                        child: LiquidGlassCallButton(
                          size: 76,
                          onTap: () {
                            final numberToCall = dialerState.enteredNumber.isNotEmpty
                                ? dialerState.enteredNumber
                                : '+91 98765 43210';
                            dialerNotifier.makeCall(numberToCall);
                          },
                        ),
                      ),

                      // Bottom clearance: ensures Call Button sits comfortably above FrostedNavBar!
                      SizedBox(height: navClearance),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadRow(List<Widget> children) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: children,
    );
  }

  Widget _buildKey(String digit, String letters, DialerViewModel notifier, {VoidCallback? onLongPress}) {
    return KeypadButton(
      digit: digit,
      letters: letters,
      size: 74,
      onTap: () => notifier.appendDigit(digit),
      onLongPress: onLongPress,
    );
  }
}
