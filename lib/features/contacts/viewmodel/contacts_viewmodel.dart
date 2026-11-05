import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contacts_repository.dart';

class ContactsState {
  final List<ContactModel> allContacts;
  final List<ContactModel> filteredContacts;
  final bool isLoading;
  final String searchQuery;

  const ContactsState({
    this.allContacts = const [],
    this.filteredContacts = const [],
    this.isLoading = false,
    this.searchQuery = '',
  });

  List<ContactModel> get favouriteContacts =>
      allContacts.where((c) => c.isFavourite).toList();

  ContactsState copyWith({
    List<ContactModel>? allContacts,
    List<ContactModel>? filteredContacts,
    bool? isLoading,
    String? searchQuery,
  }) {
    return ContactsState(
      allContacts: allContacts ?? this.allContacts,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ContactsViewModel extends StateNotifier<ContactsState> {
  final ContactsRepository _repo;

  ContactsViewModel(this._repo) : super(const ContactsState(isLoading: true)) {
    loadContacts();
  }

  Future<void> loadContacts() async {
    state = state.copyWith(isLoading: true);
    final contacts = await _repo.getContacts();
    state = state.copyWith(
      allContacts: contacts,
      filteredContacts: _applySearch(contacts, state.searchQuery),
      isLoading: false,
    );
  }

  void searchContacts(String query) {
    state = state.copyWith(
      searchQuery: query,
      filteredContacts: _applySearch(state.allContacts, query),
    );
  }

  List<ContactModel> _applySearch(List<ContactModel> contacts, String query) {
    if (query.trim().isEmpty) return contacts;
    final q = query.toLowerCase();
    return contacts.where((c) {
      final nameMatches = c.displayName.toLowerCase().contains(q);
      final phoneMatches = c.phoneNumbers.any((p) => p.replaceAll(RegExp(r'\D'), '').contains(q));
      return nameMatches || phoneMatches;
    }).toList();
  }

  Future<void> toggleFavourite(String contactId) async {
    final contactIndex = state.allContacts.indexWhere((c) => c.id == contactId);
    if (contactIndex != -1) {
      final contact = state.allContacts[contactIndex];
      final newFav = !contact.isFavourite;
      await _repo.toggleFavourite(contactId, newFav);

      final updatedList = List<ContactModel>.from(state.allContacts);
      updatedList[contactIndex] = contact.copyWith(isFavourite: newFav);
      state = state.copyWith(
        allContacts: updatedList,
        filteredContacts: _applySearch(updatedList, state.searchQuery),
      );
    }
  }

  Future<void> updateContactCustomization(ContactModel updatedContact) async {
    await _repo.updateContactCustomization(updatedContact);
    final index = state.allContacts.indexWhere((c) => c.id == updatedContact.id);
    if (index != -1) {
      final updatedList = List<ContactModel>.from(state.allContacts);
      updatedList[index] = updatedContact;
      state = state.copyWith(
        allContacts: updatedList,
        filteredContacts: _applySearch(updatedList, state.searchQuery),
      );
    }
  }

  Future<bool> createContact({
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
  }) async {
    final success = await _repo.createContact(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
    );
    if (success) {
      await loadContacts();
    }
    return success;
  }

  Future<bool> deleteContact(String contactId) async {
    final success = await _repo.deleteContact(contactId);
    if (success) {
      await loadContacts();
    }
    return success;
  }
}

final contactsViewModelProvider = StateNotifierProvider<ContactsViewModel, ContactsState>((ref) {
  final repo = ref.watch(contactsRepositoryProvider);
  return ContactsViewModel(repo);
});
