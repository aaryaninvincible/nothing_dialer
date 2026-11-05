import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/contact_model.dart';
import '../../dialer/viewmodel/dialer_viewmodel.dart';
import '../viewmodel/contacts_viewmodel.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _activeFilter = 'All'; // 'All', 'Favourites', 'Groups'
  bool _isSearching = false;

  final List<String> _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = ref.watch(contactsViewModelProvider);
    final contactsNotifier = ref.read(contactsViewModelProvider.notifier);
    final dialerNotifier = ref.read(dialerViewModelProvider.notifier);

    // Filter contacts based on top pills
    List<ContactModel> displayedContacts = contactsState.filteredContacts;
    if (_activeFilter == 'Favourites') {
      displayedContacts = displayedContacts.where((c) => c.isFavourite).toList();
    }

    // Group alphabetically
    final Map<String, List<ContactModel>> grouped = {};
    for (final contact in displayedContacts) {
      final firstLetter = contact.displayName.isNotEmpty
          ? contact.displayName[0].toUpperCase()
          : '#';
      grouped.putIfAbsent(firstLetter, () => []).add(contact);
    }
    final sortedKeys = grouped.keys.toList()..sort();

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: SafeArea(
        bottom: false,
        child: ResponsiveLayout(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Contacts',
                          style: NothingTypography.displayMedium.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                _isSearching ? Icons.close_rounded : Icons.search_rounded,
                                color: NothingColors.textPrimary,
                                size: 22,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isSearching = !_isSearching;
                                  if (!_isSearching) {
                                    _searchController.clear();
                                    contactsNotifier.searchContacts('');
                                  }
                                });
                              },
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded, color: NothingColors.textPrimary, size: 22),
                              color: NothingColors.surface,
                              onSelected: (val) {
                                if (val == 'settings') {
                                  context.push('/settings');
                                }
                              },
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(value: 'settings', child: Text('Settings')),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Search input bar if open
                  if (_isSearching)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: NothingColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: contactsNotifier.searchContacts,
                          style: NothingTypography.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'Search contacts...',
                            hintStyle: NothingTypography.bodyMedium.copyWith(color: NothingColors.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),

                  // Filter Pills: [ All ] [ Favourites ] [ Groups ]
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        _buildFilterPill('All'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Favourites'),
                        const SizedBox(width: 8),
                        _buildFilterPill('Groups'),
                      ],
                    ),
                  ),

                  // Contacts list grouped by letter
                  Expanded(
                    child: displayedContacts.isEmpty
                        ? Center(
                            child: Text(
                              'NO CONTACTS FOUND',
                              style: NothingTypography.caption.copyWith(letterSpacing: 1.5),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 4, 36, 100),
                            itemCount: sortedKeys.length,
                            itemBuilder: (context, index) {
                              final letter = sortedKeys[index];
                              final contactsInGroup = grouped[letter]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 14, bottom: 6, left: 4),
                                    child: Text(
                                      letter,
                                      style: NothingTypography.titleMedium.copyWith(
                                        color: NothingColors.textMuted,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  ...contactsInGroup.map((c) => _buildContactItem(c, dialerNotifier)),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              ),

              // Alphabet scrubber index on the right edge
              Positioned(
                right: 6,
                top: 100,
                bottom: 100,
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _alphabet.map((letter) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1.5),
                          child: Text(
                            letter,
                            style: NothingTypography.caption.copyWith(
                              fontSize: 9,
                              color: NothingColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Floating Action Button in bottom right
              Positioned(
                right: 20,
                bottom: 104,
                child: GlassButton(
                  isCircle: true,
                  width: 56,
                  height: 56,
                  backgroundColor: NothingColors.surfaceElevated,
                  borderColor: Colors.white.withOpacity(0.2),
                  onTap: () => _showAddContactDialog(context, contactsNotifier),
                  child: const Icon(Icons.add, size: 28, color: NothingColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
        });
      },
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

  Widget _buildContactItem(ContactModel contact, DialerViewModel dialerNotifier) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push('/contacts/detail', extra: contact);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: NothingColors.surface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            _buildAvatar(contact),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.displayName,
                    style: NothingTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    contact.primaryPhone,
                    style: NothingTypography.caption.copyWith(
                      color: NothingColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.call_outlined, color: NothingColors.textPrimary, size: 20),
              onPressed: () {
                if (contact.primaryPhone.isNotEmpty) {
                  dialerNotifier.makeCall(contact.primaryPhone);
                }
              },
            ),
          ],
        ),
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

  void _showAddContactDialog(BuildContext context, ContactsViewModel notifier) {
    final firstController = TextEditingController();
    final lastController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('NEW CONTACT', style: NothingTypography.dotMatrixHeader.copyWith(fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstController,
              decoration: const InputDecoration(labelText: 'First Name'),
              style: NothingTypography.bodyLarge,
            ),
            TextField(
              controller: lastController,
              decoration: const InputDecoration(labelText: 'Last Name'),
              style: NothingTypography.bodyLarge,
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              style: NothingTypography.bodyLarge,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (phoneController.text.trim().isNotEmpty) {
                await notifier.createContact(
                  firstName: firstController.text.trim(),
                  lastName: lastController.text.trim(),
                  phone: phoneController.text.trim(),
                );
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
