import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/dot_matrix_text.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/contact_model.dart';
import '../../contacts/viewmodel/contacts_viewmodel.dart';
import '../../dialer/viewmodel/dialer_viewmodel.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsState = ref.watch(contactsViewModelProvider);
    final dialerNotifier = ref.read(dialerViewModelProvider.notifier);
    final favourites = contactsState.favouriteContacts;

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: SafeArea(
        bottom: false,
        child: ResponsiveLayout(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Dot Matrix "Phone", Search, and More
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const DotMatrixText(
                      'Phone',
                      fontSize: 26,
                      letterSpacing: 2.0,
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.search_rounded, color: NothingColors.textPrimary, size: 22),
                          onPressed: () => context.go('/contacts'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert_rounded, color: NothingColors.textPrimary, size: 22),
                          onPressed: () => context.push('/settings'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Segmented Pills [ Recents ] [ Contacts ] [ Favorites ]
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _buildSegmentPill('Recents', isSelected: false, onTap: () => context.go('/recents')),
                    const SizedBox(width: 8),
                    _buildSegmentPill('Contacts', isSelected: false, onTap: () => context.go('/contacts')),
                    const SizedBox(width: 8),
                    _buildSegmentPill('Favorites', isSelected: true, onTap: () {}),
                  ],
                ),
              ),

              // Favourites Grid
              Expanded(
                child: favourites.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star_outline_rounded, size: 48, color: NothingColors.textDisabled),
                            const SizedBox(height: 12),
                            Text(
                              'NO FAVOURITES YET',
                              style: NothingTypography.dotMatrixHeader.copyWith(
                                fontSize: 16,
                                color: NothingColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Star contacts to pin them here for fast one-tap calling',
                              style: NothingTypography.caption,
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.15,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: favourites.length,
                        itemBuilder: (context, index) {
                          final contact = favourites[index];
                          return _buildFavouriteCard(context, contact, dialerNotifier);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentPill(String label, {required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: NothingTypography.bodyMedium.copyWith(
            color: isSelected ? NothingColors.textPrimary : NothingColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildFavouriteCard(
    BuildContext context,
    ContactModel contact,
    DialerViewModel dialerNotifier,
  ) {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      onTap: () {
        context.push('/contacts/detail', extra: contact);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAvatar(contact),
              GlassButton(
                isCircle: true,
                width: 38,
                height: 38,
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white.withOpacity(0.08),
                onTap: () {
                  if (contact.primaryPhone.isNotEmpty) {
                    dialerNotifier.makeCall(contact.primaryPhone);
                  }
                },
                child: const Icon(Icons.call_rounded, size: 18, color: NothingColors.textPrimary),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contact.displayName,
                style: NothingTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                contact.primaryPhone,
                style: NothingTypography.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(ContactModel contact) {
    if (contact.displayName.toLowerCase() == 'anurag') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: const DecorationImage(
            image: AssetImage('assets/images/anurag_portrait.jpg'),
            fit: BoxFit.cover,
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        ),
      );
    }
    final initial = contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : '?';
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: NothingTypography.titleMedium.copyWith(fontSize: 18),
      ),
    );
  }
}
