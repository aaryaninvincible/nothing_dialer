import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: const NothingAppBar(
        title: 'More',
        subtitle: 'Studios, Recordings & Tools',
      ),
      body: ResponsiveLayout(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            _buildSectionHeader('STUDIOS & CUSTOMIZATION'),
            GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _buildNavTile(
                    icon: Icons.wallpaper_rounded,
                    title: 'Incoming Call Studio',
                    subtitle: 'Wallpaper, blur, caller typography & live simulation',
                    onTap: () => context.push('/studio/incoming'),
                  ),
                  const Divider(color: NothingColors.borderSubtle),
                  _buildNavTile(
                    icon: Icons.font_download_outlined,
                    title: 'Font Customization Studio',
                    subtitle: '12 typographic styles including Nothing Dot Matrix',
                    onTap: () => context.push('/studio/font'),
                  ),
                  const Divider(color: NothingColors.borderSubtle),
                  _buildNavTile(
                    icon: Icons.palette_outlined,
                    title: 'Design Dashboard',
                    subtitle: 'AMOLED black intensity, glass blur & corner radius',
                    onTap: () => context.push('/customization'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildSectionHeader('MEDIA & TOOLS'),
            GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _buildNavTile(
                    icon: Icons.graphic_eq_rounded,
                    title: 'Call Recordings & Audio Notes',
                    subtitle: 'Playback library, waveforms, speed control & voice memos',
                    onTap: () => context.push('/recordings'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildSectionHeader('SYSTEM & CONFIGURATION'),
            GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _buildNavTile(
                    icon: Icons.phone_android_rounded,
                    title: 'Default Dialer & Permissions',
                    subtitle: 'Manage phone handler role and Android permissions',
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Developer Card
            GlassContainer(
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: const Icon(Icons.code_rounded, color: NothingColors.textPrimary, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DEVELOPER',
                        style: NothingTypography.caption.copyWith(
                          fontSize: 9,
                          letterSpacing: 1.5,
                          color: NothingColors.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'aaryaninvincible',
                        style: NothingTypography.titleMedium.copyWith(
                          fontSize: 14,
                          letterSpacing: 0.8,
                          color: NothingColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'v1.0.0-test',
                      style: NothingTypography.caption.copyWith(
                        fontSize: 10,
                        color: NothingColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: NothingColors.textPrimary, size: 20),
      ),
      title: Text(title, style: NothingTypography.titleMedium.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: NothingTypography.caption),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: NothingColors.textSecondary),
      onTap: onTap,
    );
  }
}
