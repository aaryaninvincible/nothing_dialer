import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';

class CustomizationDashboardScreen extends ConsumerStatefulWidget {
  const CustomizationDashboardScreen({super.key});

  @override
  ConsumerState<CustomizationDashboardScreen> createState() => _CustomizationDashboardScreenState();
}

class _CustomizationDashboardScreenState extends ConsumerState<CustomizationDashboardScreen> {
  String _selectedTheme = 'Dot Matrix'; // 'Default', 'Dot Matrix', 'Minimal', 'Glass'
  String _selectedFont = 'Nothing Dot Matrix';
  int _selectedColor = 0xFFFFFFFF;
  double _nameSize = 32.0;
  String _nameStyle = 'Bold'; // 'Bold', 'Italic', 'Underline'

  final List<int> _colorPalette = [
    0xFFFFFFFF, // Pure White
    0xFFE5E7EB, // Off-white
    0xFF9CA3AF, // Silver
    0xFF60A5FA, // Ice Blue
    0xFF4B5563, // Dark Slate
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(customizationProvider);
    final notifier = ref.read(customizationProvider.notifier);

    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: const NothingAppBar(
        title: 'Customization',
        subtitle: 'Theme, Call Screen, Fonts & Style',
        showBackButton: true,
      ),
      body: ResponsiveLayout(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Theme Customization Section matching bottom mockup
              _buildSectionTitle('Theme Customization'),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildThemeCard('Default', Icons.phone_android_rounded),
                  _buildThemeCard('Dot Matrix', Icons.dialpad_rounded),
                  _buildThemeCard('Minimal', Icons.crop_portrait_rounded),
                  _buildThemeCard('Glass', Icons.blur_on_rounded),
                ],
              ),

              const SizedBox(height: 24),

              // 2. Call Screen Customization Section matching bottom mockup
              _buildSectionTitle('Call Screen Customization'),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCallScreenFeatureCard('Wallpaper', Icons.image_outlined, () {
                    context.push('/studio/incoming');
                  }),
                  _buildCallScreenFeatureCard('Profile Style', Icons.account_circle_outlined, () {
                    context.push('/studio/incoming');
                  }),
                  _buildCallScreenFeatureCard('Layout Style', Icons.view_quilt_outlined, () {
                    context.push('/studio/incoming');
                  }),
                ],
              ),

              const SizedBox(height: 24),

              // 3. Font Styles Radio List matching bottom mockup
              _buildSectionTitle('Font Styles'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F0F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  children: [
                    _buildFontRadioTile('Anurag', 'Nothing Dot Matrix', FontStyleCategory.nothingDotMatrix),
                    const Divider(color: Colors.white10, height: 1),
                    _buildFontRadioTile('Anurag', 'Claude Sans', FontStyleCategory.claudeSans),
                    const Divider(color: Colors.white10, height: 1),
                    _buildFontRadioTile('Anurag', 'Modern', FontStyleCategory.modernSans),
                    const Divider(color: Colors.white10, height: 1),
                    _buildFontRadioTile('Anurag', 'Minimal', FontStyleCategory.minimalSans),
                    const Divider(color: Colors.white10, height: 1),
                    _buildFontRadioTile('Anurag', 'Mono', FontStyleCategory.monospaced),
                    const Divider(color: Colors.white10, height: 1),
                    _buildFontRadioTile('Anurag', 'Serif', FontStyleCategory.elegantSerif),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 4. Text & Color Customization matching bottom mockup
              _buildSectionTitle('Text & Color Customization'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F0F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Preview Badge [ Anurag  x ]
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.white.withOpacity(0.05), blurRadius: 10),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Anurag',
                            style: TextStyle(
                              fontSize: _nameSize * 0.7,
                              fontWeight: _nameStyle == 'Bold' ? FontWeight.bold : FontWeight.normal,
                              fontStyle: _nameStyle == 'Italic' ? FontStyle.italic : FontStyle.normal,
                              decoration: _nameStyle == 'Underline' ? TextDecoration.underline : TextDecoration.none,
                              color: Color(_selectedColor),
                            ),
                          ),
                          const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Color Swatches
                    Row(
                      children: _colorPalette.map((colorVal) {
                        final isSelected = _selectedColor == colorVal;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = colorVal),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(colorVal),
                              border: Border.all(
                                color: isSelected ? NothingColors.nothingRed : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // Name Size Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Name Size', style: NothingTypography.caption),
                        Text('${_nameSize.toInt()} sp', style: NothingTypography.caption.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(trackHeight: 3),
                      child: Slider(
                        value: _nameSize,
                        min: 20,
                        max: 44,
                        divisions: 24,
                        activeColor: Colors.white,
                        inactiveColor: Colors.white12,
                        onChanged: (v) => setState(() => _nameSize = v),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Name Style Pills: [ Bold ] [ Italic ] [ Underline ]
                    Text('Name Style', style: NothingTypography.caption),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildStylePill('Bold'),
                        const SizedBox(width: 8),
                        _buildStylePill('Italic'),
                        const SizedBox(width: 8),
                        _buildStylePill('Underline'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 5. AMOLED & Glass Surface Sliders
              _buildSectionTitle('Glass & AMOLED Depth'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F0F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  children: [
                    _buildSlider(
                      label: 'Glass Panel Opacity',
                      value: settings.glassOpacity,
                      min: 0.2,
                      max: 0.95,
                      divisions: 15,
                      displayValue: '${(settings.glassOpacity * 100).toInt()}%',
                      onChanged: (v) => notifier.updateSettings(settings.copyWith(glassOpacity: v)),
                    ),
                    _buildSlider(
                      label: 'Background Blur Intensity',
                      value: settings.blurIntensity,
                      min: 0.0,
                      max: 30.0,
                      divisions: 30,
                      displayValue: '${settings.blurIntensity.toInt()} px',
                      onChanged: (v) => notifier.updateSettings(settings.copyWith(blurIntensity: v)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Save & Apply Button
              GlassButton(
                height: 52,
                borderRadius: 16,
                backgroundColor: Colors.white.withOpacity(0.15),
                borderColor: Colors.white.withOpacity(0.3),
                onTap: () {
                  final cat = _fontCategoryFromName(_selectedFont);
                  notifier.updateSettings(settings.copyWith(
                    globalFontCategory: cat.name,
                    callerNameFontSize: _nameSize,
                    callerNameColorValue: _selectedColor,
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Customization presets saved!')),
                  );
                },
                child: Text(
                  'APPLY ALL CHANGES',
                  style: NothingTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: NothingTypography.titleMedium.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildThemeCard(String title, IconData icon) {
    final isSelected = _selectedTheme == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedTheme = title),
      child: Column(
        children: [
          Container(
            width: 74,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: Colors.white.withOpacity(0.12), blurRadius: 10)]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  width: 20,
                  height: 3,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
                Icon(icon, color: Colors.white70, size: 28),
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.call, size: 12, color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: NothingTypography.caption.copyWith(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
              color: isSelected ? Colors.white : Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallScreenFeatureCard(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 105,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F0F),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: NothingTypography.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFontRadioTile(String previewName, String fontLabel, FontStyleCategory category) {
    final isSelected = _selectedFont == fontLabel;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedFont = fontLabel),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  previewName,
                  style: NothingTypography.getStyle(
                    category,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  fontLabel,
                  style: NothingTypography.caption.copyWith(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? Colors.white : Colors.white24,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStylePill(String style) {
    final isSelected = _nameStyle == style;
    return GestureDetector(
      onTap: () => setState(() => _nameStyle = style),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.white.withOpacity(0.4) : Colors.white.withOpacity(0.12),
          ),
        ),
        child: Text(
          style,
          style: NothingTypography.caption.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
            color: isSelected ? Colors.white : Colors.white60,
          ),
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String displayValue,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: NothingTypography.caption),
            Text(displayValue, style: NothingTypography.caption.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: Colors.white,
          inactiveColor: Colors.white12,
          onChanged: onChanged,
        ),
      ],
    );
  }

  FontStyleCategory _fontCategoryFromName(String label) {
    switch (label) {
      case 'Nothing Dot Matrix':
        return FontStyleCategory.nothingDotMatrix;
      case 'Claude Sans':
        return FontStyleCategory.claudeSans;
      case 'Modern':
        return FontStyleCategory.modernSans;
      case 'Minimal':
        return FontStyleCategory.minimalSans;
      case 'Mono':
        return FontStyleCategory.monospaced;
      case 'Serif':
        return FontStyleCategory.elegantSerif;
      default:
        return FontStyleCategory.nothingDotMatrix;
    }
  }
}
