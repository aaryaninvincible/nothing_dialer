import 'package:flutter/material.dart';
import '../theme/nothing_colors.dart';
import '../theme/nothing_typography.dart';
import 'glass_button.dart';

class NothingAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;

  const NothingAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBackButton = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        child: Row(
          children: [
            if (showBackButton)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GlassButton(
                  isCircle: true,
                  width: 40,
                  height: 40,
                  padding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: NothingColors.textPrimary),
                ),
              )
            else if (leading != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: leading!,
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: NothingTypography.dotMatrixHeader.copyWith(
                      fontSize: 20,
                      letterSpacing: 1.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: NothingTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            ...?actions,
          ],
        ),
      ),
    );
  }
}
