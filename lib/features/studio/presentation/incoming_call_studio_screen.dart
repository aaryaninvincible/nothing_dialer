import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/platform/telecom_bridge.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/contact_model.dart';
import '../../contacts/viewmodel/contacts_viewmodel.dart';

class IncomingCallStudioScreen extends ConsumerStatefulWidget {
  final ContactModel? targetContact;

  const IncomingCallStudioScreen({super.key, this.targetContact});

  @override
  ConsumerState<IncomingCallStudioScreen> createState() => _IncomingCallStudioScreenState();
}

class _IncomingCallStudioScreenState extends ConsumerState<IncomingCallStudioScreen> {
  String? _wallpaperPath;
  double _blur = 4.0;
  double _darkening = 0.35;
  String _avatarShape = 'circle';
  String _fontCategory = 'nothingDotMatrix';
  double _fontSize = 30.0;
  int _fontWeight = 600;
  int _textColorValue = 0xFFFFFFFF;
  bool _swipeToAnswer = true;

  @override
  void initState() {
    super.initState();
    final globalSettings = ref.read(customizationProvider);
    if (widget.targetContact != null) {
      final c = widget.targetContact!;
      _wallpaperPath = c.customWallpaperPath ?? globalSettings.globalWallpaperPath;
      _fontCategory = c.fontCategory;
      _fontSize = c.fontSize;
      _fontWeight = c.fontWeight;
      _textColorValue = c.textColorValue;
      _avatarShape = c.avatarShape;
      _blur = globalSettings.wallpaperBlur;
      _darkening = globalSettings.wallpaperDarkening;
      _swipeToAnswer = globalSettings.swipeToAnswer;
    } else {
      _wallpaperPath = globalSettings.globalWallpaperPath;
      _fontCategory = globalSettings.globalFontCategory;
      _fontSize = globalSettings.callerNameFontSize;
      _fontWeight = globalSettings.callerNameFontWeight;
      _textColorValue = globalSettings.callerNameColorValue;
      _avatarShape = globalSettings.avatarShape;
      _blur = globalSettings.wallpaperBlur;
      _darkening = globalSettings.wallpaperDarkening;
      _swipeToAnswer = globalSettings.swipeToAnswer;
    }
  }

  Future<void> _pickWallpaper() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _wallpaperPath = result.files.single.path;
      });
    }
  }

  void _resetToAmoledBlack() {
    setState(() {
      _wallpaperPath = null;
    });
  }

  Future<void> _saveChanges() async {
    final globalSettings = ref.read(customizationProvider);
    if (widget.targetContact != null) {
      final updated = widget.targetContact!.copyWith(
        customWallpaperPath: _wallpaperPath,
        fontCategory: _fontCategory,
        fontSize: _fontSize,
        fontWeight: _fontWeight,
        textColorValue: _textColorValue,
        avatarShape: _avatarShape,
      );
      await ref.read(contactsViewModelProvider.notifier).updateContactCustomization(updated);
    } else {
      final updated = globalSettings.copyWith(
        globalWallpaperPath: _wallpaperPath,
        wallpaperBlur: _blur,
        wallpaperDarkening: _darkening,
        globalFontCategory: _fontCategory,
        callerNameFontSize: _fontSize,
        callerNameFontWeight: _fontWeight,
        callerNameColorValue: _textColorValue,
        avatarShape: _avatarShape,
        swipeToAnswer: _swipeToAnswer,
      );
      await ref.read(customizationProvider.notifier).updateSettings(updated);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Call screen customization saved!'), duration: Duration(seconds: 2)),
      );
    }
  }

  void _simulateLiveIncomingCall() {
    final name = widget.targetContact?.displayName ?? 'Carl Pei';
    final number = widget.targetContact?.primaryPhone ?? '+1 (555) 019-2831';
    TelecomBridge.simulateIncomingCall(number, name);
    context.push('/incoming_call');
  }

  @override
  Widget build(BuildContext context) {
    final previewName = widget.targetContact?.displayName ?? 'Carl Pei';
    final previewNumber = widget.targetContact?.primaryPhone ?? '+1 (555) 019-2831';

    final selectedFont = FontStyleCategory.values.firstWhere(
      (c) => c.name == _fontCategory,
      orElse: () => FontStyleCategory.nothingDotMatrix,
    );

    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: NothingAppBar(
        title: 'Call Studio',
        subtitle: widget.targetContact != null
            ? 'For ${widget.targetContact!.displayName}'
            : 'Default Incoming Screen',
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GlassButton(
              height: 38,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: Colors.white.withOpacity(0.15),
              onTap: _saveChanges,
              child: Text(
                'APPLY',
                style: NothingTypography.caption.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
            ),
          ),
        ],
      ),
      body: ResponsiveLayout(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live Interactive Preview Card
              Text(
                'LIVE PREVIEW',
                style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                height: 320,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Wallpaper
                      if (_wallpaperPath != null && File(_wallpaperPath!).existsSync())
                        Image.file(File(_wallpaperPath!), fit: BoxFit.cover)
                      else
                        Container(color: NothingColors.black),

                      // Blur & Darkening
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                        child: Container(color: Colors.black.withOpacity(_darkening)),
                      ),

                      // Content Mockup
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Text(
                                  'INCOMING CALL',
                                  style: NothingTypography.caption.copyWith(
                                    letterSpacing: 2.0,
                                    color: NothingColors.textMuted,
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildPreviewAvatar(),
                                const SizedBox(height: 12),
                                Text(
                                  previewName,
                                  textAlign: TextAlign.center,
                                  style: NothingTypography.getStyle(
                                    selectedFont,
                                    fontSize: _fontSize * 0.75,
                                    fontWeight: FontWeight.values.firstWhere(
                                      (w) => w.value == _fontWeight,
                                      orElse: () => FontWeight.w600,
                                    ),
                                    color: Color(_textColorValue),
                                  ),
                                ),
                                Text(
                                  previewNumber,
                                  style: NothingTypography.caption.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                            // Mini Action buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: NothingColors.callRed,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.call_end, size: 20, color: Colors.white),
                                ),
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: NothingColors.callGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.call, size: 20, color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Simulation trigger button
              GlassButton(
                height: 44,
                borderRadius: 14,
                backgroundColor: Colors.white.withOpacity(0.08),
                onTap: _simulateLiveIncomingCall,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_circle_outline_rounded, size: 18, color: NothingColors.textPrimary),
                    const SizedBox(width: 8),
                    Text(
                      'TEST FULL INCOMING SCREEN',
                      style: NothingTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: NothingColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Background Section
              _buildSectionHeader('BACKGROUND & WALLPAPER'),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GlassButton(
                            height: 42,
                            borderRadius: 12,
                            onTap: _pickWallpaper,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.image_outlined, size: 16, color: NothingColors.textPrimary),
                                const SizedBox(width: 6),
                                Text('CHOOSE PHOTO', style: NothingTypography.caption.copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassButton(
                            height: 42,
                            borderRadius: 12,
                            onTap: _resetToAmoledBlack,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.dark_mode_outlined, size: 16, color: NothingColors.textPrimary),
                                const SizedBox(width: 6),
                                Text('PURE AMOLED', style: NothingTypography.caption.copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSlider(
                      label: 'WALLPAPER BLUR',
                      value: _blur,
                      min: 0,
                      max: 20,
                      divisions: 20,
                      displayValue: '${_blur.toInt()} px',
                      onChanged: (v) => setState(() => _blur = v),
                    ),
                    _buildSlider(
                      label: 'DARKENING OVERLAY',
                      value: _darkening,
                      min: 0.0,
                      max: 0.8,
                      divisions: 16,
                      displayValue: '${(_darkening * 100).toInt()}%',
                      onChanged: (v) => setState(() => _darkening = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Typography Section
              _buildSectionHeader('CALLER NAME TYPOGRAPHY'),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FONT STYLE', style: NothingTypography.caption),
                    const SizedBox(height: 8),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _fontCategory,
                          isExpanded: true,
                          dropdownColor: NothingColors.surface,
                          items: FontStyleCategory.values.map((cat) {
                            return DropdownMenuItem<String>(
                              value: cat.name,
                              child: Text(cat.label, style: NothingTypography.bodyLarge.copyWith(fontSize: 14)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _fontCategory = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSlider(
                      label: 'FONT SIZE',
                      value: _fontSize,
                      min: 20,
                      max: 44,
                      divisions: 24,
                      displayValue: '${_fontSize.toInt()} sp',
                      onChanged: (v) => setState(() => _fontSize = v),
                    ),
                    const SizedBox(height: 8),
                    Text('TEXT COLOR PRESET', style: NothingTypography.caption),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildColorPill(0xFFFFFFFF, 'Pure White'),
                        const SizedBox(width: 8),
                        _buildColorPill(0xFFD1D5DB, 'Silver'),
                        const SizedBox(width: 8),
                        _buildColorPill(0xFFE5E7EB, 'Platinum'),
                        const SizedBox(width: 8),
                        _buildColorPill(0xFFA1A1A1, 'Muted Gray'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Profile Avatar Shape Section
              _buildSectionHeader('PROFILE PORTRAIT PRESENTATION'),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAvatarShapeOption('circle', 'CIRCULAR', Icons.circle_outlined),
                    _buildAvatarShapeOption('square', 'SQUIRCLE', Icons.crop_square_rounded),
                    _buildAvatarShapeOption('full', 'FULL SCREEN', Icons.fullscreen_rounded),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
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

  Widget _buildPreviewAvatar() {
    final photo = widget.targetContact?.photo;
    if (photo != null) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: _avatarShape == 'square' ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: _avatarShape == 'square' ? BorderRadius.circular(16) : null,
          image: DecorationImage(image: MemoryImage(photo), fit: BoxFit.cover),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
      );
    }
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: _avatarShape == 'square' ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: _avatarShape == 'square' ? BorderRadius.circular(16) : null,
        color: Colors.white.withOpacity(0.1),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      alignment: Alignment.center,
      child: Text(
        'C',
        style: NothingTypography.titleMedium.copyWith(fontSize: 24),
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
          activeColor: NothingColors.textPrimary,
          inactiveColor: Colors.white.withOpacity(0.1),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildColorPill(int colorValue, String tooltip) {
    final isSelected = _textColorValue == colorValue;
    return GestureDetector(
      onTap: () => setState(() => _textColorValue = colorValue),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(colorValue),
          border: Border.all(
            color: isSelected ? NothingColors.nothingRed : Colors.transparent,
            width: 2.5,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarShapeOption(String shape, String label, IconData icon) {
    final isSelected = _avatarShape == shape;
    return GestureDetector(
      onTap: () => setState(() => _avatarShape = shape),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white.withOpacity(0.15) : NothingColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.06),
              ),
            ),
            child: Icon(icon, color: isSelected ? NothingColors.textPrimary : NothingColors.textSecondary, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: NothingTypography.caption.copyWith(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
              color: isSelected ? NothingColors.textPrimary : NothingColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
