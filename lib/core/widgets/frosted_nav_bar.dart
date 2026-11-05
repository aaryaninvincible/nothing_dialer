import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/nothing_colors.dart';
import '../theme/nothing_typography.dart';

class FrostedNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FrostedNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navBottomMargin = bottomInset > 0 ? bottomInset + 4 : 16.0;

    return Container(
      margin: EdgeInsets.only(left: 18, right: 18, bottom: navBottomMargin),
      height: 66,
      decoration: BoxDecoration(
        color: const Color(0xFF141416).withOpacity(0.82),
        borderRadius: BorderRadius.circular(33),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(33),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(0, Icons.star_border_rounded, Icons.star_rounded, 'Favourites'),
              _buildNavItem(1, Icons.access_time_rounded, Icons.access_time_filled_rounded, 'Recents'),
              _buildNavItem(2, Icons.dialpad_rounded, Icons.dialpad_rounded, 'Dialer'),
              _buildNavItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Contacts'),
              _buildNavItem(4, Icons.voicemail_rounded, Icons.voicemail_rounded, 'Voicemail'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withOpacity(0.16) : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  border: isSelected
                      ? Border.all(color: Colors.white.withOpacity(0.18), width: 0.8)
                      : null,
                ),
                child: Icon(
                  isSelected ? filledIcon : outlineIcon,
                  size: 21,
                  color: isSelected ? NothingColors.textPrimary : Colors.white.withOpacity(0.42),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: NothingTypography.caption.copyWith(
                  fontSize: 9.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? NothingColors.textPrimary : Colors.white.withOpacity(0.40),
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
