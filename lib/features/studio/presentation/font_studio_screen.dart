import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../contacts/viewmodel/contacts_viewmodel.dart';

class FontStudioScreen extends ConsumerStatefulWidget {
  const FontStudioScreen({super.key});

  @override
  ConsumerState<FontStudioScreen> createState() => _FontStudioScreenState();
}

class _FontStudioScreenState extends ConsumerState<FontStudioScreen> {
  late String _selectedFontCategory;
  late double _fontSize;
  late double _letterSpacing;
  int _fontWeight = 600;

  @override
  void initState() {
    super.initState();
    final current = ref.read(customizationProvider);
    _selectedFontCategory = current.globalFontCategory;
    _fontSize = current.callerNameFontSize;
    _letterSpacing = current.letterSpacing;
    _fontWeight = current.callerNameFontWeight;
  }

  Future<void> _saveFont() async {
    final current = ref.read(customizationProvider);
    final updated = current.copyWith(
      globalFontCategory: _selectedFontCategory,
      callerNameFontSize: _fontSize,
      letterSpacing: _letterSpacing,
      callerNameFontWeight: _fontWeight,
    );
    await ref.read(customizationProvider.notifier).updateSettings(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Typography presets applied globally!'), duration: Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = ref.watch(contactsViewModelProvider);
    final sampleName = contactsState.allContacts.isNotEmpty
        ? contactsState.allContacts.first.displayName
        : 'Carl Pei';

    final activeCategory = FontStyleCategory.values.firstWhere(
      (c) => c.name == _selectedFontCategory,
      orElse: () => FontStyleCategory.nothingDotMatrix,
    );

    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: NothingAppBar(
        title: 'Font Studio',
        subtitle: 'Typographic Design Presets',
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GlassButton(
              height: 38,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: Colors.white.withOpacity(0.15),
              onTap: _saveFont,
              child: Text(
                'SAVE',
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
              // Typography Preview Banner
              Text(
                'ACTIVE TYPOGRAPHY PREVIEW',
                style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      sampleName,
                      textAlign: TextAlign.center,
                      style: NothingTypography.getStyle(
                        activeCategory,
                        fontSize: _fontSize,
                        fontWeight: FontWeight.values.firstWhere(
                          (w) => w.value == _fontWeight,
                          orElse: () => FontWeight.w600,
                        ),
                        letterSpacing: _letterSpacing,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '+1 (555) 019-2831 • INCOMING',
                      style: NothingTypography.caption.copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        activeCategory.label.toUpperCase(),
                        style: NothingTypography.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                          color: NothingColors.silver,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Fine-tuning Controls
              Text(
                'METRIC ADJUSTMENTS',
                style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSliderRow(
                      label: 'FONT SIZE',
                      value: _fontSize,
                      min: 18,
                      max: 42,
                      divisions: 24,
                      displayValue: '${_fontSize.toInt()} sp',
                      onChanged: (v) => setState(() => _fontSize = v),
                    ),
                    _buildSliderRow(
                      label: 'LETTER SPACING',
                      value: _letterSpacing,
                      min: 0.0,
                      max: 4.0,
                      divisions: 20,
                      displayValue: _letterSpacing.toStringAsFixed(1),
                      onChanged: (v) => setState(() => _letterSpacing = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Font Presets Selection List (12 categories)
              Text(
                'AVAILABLE TYPOGRAPHY STYLES',
                style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: FontStyleCategory.values.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final cat = FontStyleCategory.values[index];
                  final isSelected = _selectedFontCategory == cat.name;

                  return GlassContainer(
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    borderColor: isSelected ? Colors.white.withOpacity(0.35) : null,
                    backgroundColor: isSelected ? Colors.white.withOpacity(0.12) : null,
                    onTap: () {
                      setState(() {
                        _selectedFontCategory = cat.name;
                      });
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat.label,
                                style: NothingTypography.getStyle(
                                  cat,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                cat.description,
                                style: NothingTypography.caption.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle_rounded, color: NothingColors.textPrimary, size: 20)
                        else
                          Icon(Icons.circle_outlined, color: NothingColors.textDisabled, size: 20),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliderRow({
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
}
