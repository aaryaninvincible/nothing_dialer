import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/nothing_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/contact_model.dart';
import '../../dialer/viewmodel/dialer_viewmodel.dart';
import '../viewmodel/contacts_viewmodel.dart';

class ContactDetailScreen extends ConsumerWidget {
  final ContactModel contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsState = ref.watch(contactsViewModelProvider);
    final contactsNotifier = ref.read(contactsViewModelProvider.notifier);
    final dialerNotifier = ref.read(dialerViewModelProvider.notifier);

    // Refresh contact from state if updated
    final currentContact = contactsState.allContacts.firstWhere(
      (c) => c.id == contact.id,
      orElse: () => contact,
    );

    return Scaffold(
      backgroundColor: NothingColors.black,
      appBar: NothingAppBar(
        title: 'Contact Info',
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GlassButton(
              isCircle: true,
              width: 40,
              height: 40,
              padding: EdgeInsets.zero,
              onTap: () => contactsNotifier.toggleFavourite(currentContact.id),
              child: Icon(
                currentContact.isFavourite ? Icons.star_rounded : Icons.star_border_rounded,
                size: 20,
                color: currentContact.isFavourite ? NothingColors.silver : NothingColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: ResponsiveLayout(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Avatar & Name Card
              GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildLargeAvatar(currentContact),
                    const SizedBox(height: 16),
                    Text(
                      currentContact.displayName,
                      textAlign: TextAlign.center,
                      style: NothingTypography.getStyle(
                        FontStyleCategory.values.firstWhere(
                          (c) => c.name == currentContact.fontCategory,
                          orElse: () => FontStyleCategory.nothingDotMatrix,
                        ),
                        fontSize: currentContact.fontSize,
                        fontWeight: FontWeight.values.firstWhere(
                          (w) => w.value == currentContact.fontWeight,
                          orElse: () => FontWeight.w600,
                        ),
                        color: Color(currentContact.textColorValue),
                      ),
                    ),
                    if (currentContact.primaryPhone.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        currentContact.primaryPhone,
                        style: NothingTypography.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Quick Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildActionCircle(
                          icon: Icons.call_rounded,
                          label: 'CALL',
                          onTap: () {
                            if (currentContact.primaryPhone.isNotEmpty) {
                              dialerNotifier.makeCall(currentContact.primaryPhone);
                            }
                          },
                        ),
                        const SizedBox(width: 24),
                        _buildActionCircle(
                          icon: Icons.message_outlined,
                          label: 'MESSAGE',
                          onTap: () {
                            if (currentContact.primaryPhone.isNotEmpty) {
                              launchUrl(Uri.parse('sms:${currentContact.primaryPhone}'));
                            }
                          },
                        ),
                        const SizedBox(width: 24),
                        _buildActionCircle(
                          icon: Icons.palette_outlined,
                          label: 'STUDIO',
                          onTap: () {
                            context.push('/studio/incoming', extra: currentContact);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Phone Numbers List
              if (currentContact.phoneNumbers.isNotEmpty)
                GlassContainer(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PHONE NUMBERS',
                        style: NothingTypography.caption.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...currentContact.phoneNumbers.map((phone) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(phone, style: NothingTypography.titleMedium.copyWith(fontSize: 16)),
                                    Text('Mobile', style: NothingTypography.caption),
                                  ],
                                ),
                                GlassButton(
                                  isCircle: true,
                                  width: 36,
                                  height: 36,
                                  padding: EdgeInsets.zero,
                                  onTap: () => dialerNotifier.makeCall(phone),
                                  child: const Icon(Icons.call, size: 16, color: NothingColors.textPrimary),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Advanced Customization Section for this contact
              GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PER-CONTACT CALL SCREEN',
                      style: NothingTypography.caption.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.style_outlined, color: NothingColors.textPrimary),
                      title: Text('Caller Typography & Background', style: NothingTypography.titleMedium.copyWith(fontSize: 15)),
                      subtitle: Text('Customize incoming wallpaper, typography, and avatar style', style: NothingTypography.caption),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: NothingColors.textSecondary),
                      onTap: () {
                        context.push('/studio/incoming', extra: currentContact);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Delete Button
              GlassButton(
                height: 50,
                borderRadius: 16,
                backgroundColor: NothingColors.nothingRed.withOpacity(0.12),
                borderColor: NothingColors.nothingRed.withOpacity(0.3),
                onTap: () => _confirmDelete(context, contactsNotifier, currentContact),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.delete_outline_rounded, color: NothingColors.nothingRed, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'DELETE CONTACT',
                      style: NothingTypography.caption.copyWith(
                        color: NothingColors.nothingRed,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLargeAvatar(ContactModel contact) {
    if (contact.photo != null) {
      return Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          shape: contact.avatarShape == 'square' ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: contact.avatarShape == 'square' ? BorderRadius.circular(20) : null,
          image: DecorationImage(image: MemoryImage(contact.photo!), fit: BoxFit.cover),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
        ),
      );
    }
    final initial = contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : '?';
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: contact.avatarShape == 'square' ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: contact.avatarShape == 'square' ? BorderRadius.circular(20) : null,
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: NothingTypography.displayMedium.copyWith(fontSize: 32),
      ),
    );
  }

  Widget _buildActionCircle({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        GlassButton(
          isCircle: true,
          width: 50,
          height: 50,
          padding: EdgeInsets.zero,
          onTap: onTap,
          child: Icon(icon, color: NothingColors.textPrimary, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: NothingTypography.caption.copyWith(fontSize: 10, letterSpacing: 0.8),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, ContactsViewModel notifier, ContactModel contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Contact?', style: NothingTypography.titleMedium),
        content: Text('Are you sure you want to delete ${contact.displayName}?', style: NothingTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: NothingTypography.caption.copyWith(color: NothingColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await notifier.deleteContact(contact.id);
              Navigator.of(ctx).pop();
              if (context.mounted) {
                context.pop();
              }
            },
            child: Text('Delete', style: NothingTypography.caption.copyWith(color: NothingColors.nothingRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
