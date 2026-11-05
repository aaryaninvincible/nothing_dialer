import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/platform/telecom_bridge.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDefaultDialer = false;
  bool _contactsGranted = false;
  bool _phoneGranted = false;
  bool _micGranted = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final isDefault = await TelecomBridge.isDefaultDialer();
    final contacts = await Permission.contacts.isGranted;
    final phone = await Permission.phone.isGranted;
    final mic = await Permission.microphone.isGranted;

    if (mounted) {
      setState(() {
        _isDefaultDialer = isDefault;
        _contactsGranted = contacts;
        _phoneGranted = phone;
        _micGranted = mic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: const NothingAppBar(
        title: 'Settings',
        subtitle: 'Dialer Role & Permissions',
        showBackButton: true,
      ),
      body: ResponsiveLayout(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Default Dialer Status Card
              Text('DEFAULT PHONE APP', style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isDefaultDialer ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                          color: _isDefaultDialer ? NothingColors.callGreen : NothingColors.silver,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _isDefaultDialer ? 'Active Default Phone App' : 'Companion Dialer Mode',
                            style: NothingTypography.titleMedium.copyWith(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isDefaultDialer
                          ? 'Nothing Dialer is handling your device calls directly via Android Telecom InCallService.'
                          : 'Set Nothing Dialer as your default phone app to unlock seamless full-screen incoming call UI and native telecom management.',
                      style: NothingTypography.caption.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    if (!_isDefaultDialer)
                      GlassButton(
                        height: 42,
                        borderRadius: 14,
                        backgroundColor: Colors.white.withOpacity(0.12),
                        onTap: () async {
                          await TelecomBridge.requestDefaultDialerRole();
                          await _checkStatus();
                        },
                        child: Text(
                          'SET AS DEFAULT DIALER',
                          style: NothingTypography.caption.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Permissions Checklist
              Text('REQUIRED PERMISSIONS', style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    _buildPermissionTile(
                      title: 'Phone & Telephony',
                      subtitle: 'Required to make, answer, and manage cellular calls',
                      isGranted: _phoneGranted,
                      onRequest: () async {
                        await Permission.phone.request();
                        _checkStatus();
                      },
                    ),
                    const Divider(color: NothingColors.borderSubtle),
                    _buildPermissionTile(
                      title: 'Contacts Access',
                      subtitle: 'Used to read device contacts and caller identities',
                      isGranted: _contactsGranted,
                      onRequest: () async {
                        await Permission.contacts.request();
                        _checkStatus();
                      },
                    ),
                    const Divider(color: NothingColors.borderSubtle),
                    _buildPermissionTile(
                      title: 'Microphone',
                      subtitle: 'Used for recording call audio notes and memos',
                      isGranted: _micGranted,
                      onRequest: () async {
                        await Permission.microphone.request();
                        _checkStatus();
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // About Nothing Dialer
              Text('ABOUT', style: NothingTypography.caption.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NOTHING DIALER (v1.0.0)', style: NothingTypography.dotMatrixHeader.copyWith(fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(
                      'A minimalist Android phone dialer inspired by the aesthetic of Nothing OS and the reliability of Google Phone. Powered by Flutter, Clean Architecture, and Android Telecom APIs.',
                      style: NothingTypography.caption.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Text(
                        'DEVELOPER: aaryaninvincible',
                        style: NothingTypography.caption.copyWith(
                          color: NothingColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Pure AMOLED Black • Glassmorphism • Dot Matrix', style: NothingTypography.caption.copyWith(color: NothingColors.textMuted)),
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

  Widget _buildPermissionTile({
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onRequest,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: NothingTypography.titleMedium.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: NothingTypography.caption),
      trailing: isGranted
          ? const Icon(Icons.check_circle_rounded, color: NothingColors.callGreen, size: 22)
          : GlassButton(
              height: 32,
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              backgroundColor: Colors.white.withOpacity(0.08),
              onTap: onRequest,
              child: Text('ALLOW', style: NothingTypography.caption.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
    );
  }
}
