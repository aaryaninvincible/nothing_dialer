import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../local/app_database.dart';
import '../models/contact_model.dart';

class ContactsRepository {
  Future<List<ContactModel>> getContacts() async {
    final db = await AppDatabase.instance;
    final overridesList = await db.query('contact_overrides');
    final Map<String, Map<String, dynamic>> overridesMap = {
      for (var o in overridesList) o['id'] as String: o,
    };

    List<ContactModel> results = [];

    final permissionStatus = await Permission.contacts.status;
    bool hasPermission = permissionStatus.isGranted;

    if (!hasPermission) {
      final requested = await Permission.contacts.request();
      hasPermission = requested.isGranted;
    }

    if (hasPermission) {
      try {
        final deviceContacts = await FlutterContacts.getContacts(
          withProperties: true,
          withPhoto: true,
        );

        if (deviceContacts.isNotEmpty) {
          for (final dc in deviceContacts) {
            final override = overridesMap[dc.id];
            results.add(ContactModel(
              id: dc.id,
              displayName: dc.displayName.isNotEmpty ? dc.displayName : 'Unknown',
              phoneNumbers: dc.phones.map((p) => p.number).toList(),
              emails: dc.emails.map((e) => e.address).toList(),
              photo: dc.photo,
              isFavourite: override != null && (override['isFavourite'] as int? ?? 0) == 1,
              customWallpaperPath: override?['customWallpaperPath'] as String?,
              fontCategory: override?['fontCategory'] as String? ?? 'nothingDotMatrix',
              fontSize: (override?['fontSize'] as num?)?.toDouble() ?? 28.0,
              fontWeight: override?['fontWeight'] as int? ?? 600,
              textColorValue: override?['textColorValue'] as int? ?? 0xFFFFFFFF,
              avatarShape: override?['avatarShape'] as String? ?? 'circle',
            ));
          }
        }
      } catch (_) {}
    }

    // If device contact list is empty (e.g. fresh emulator or permissions pending), provide starter contacts
    if (results.isEmpty) {
      results = _getDefaultMockContacts(overridesMap);
    }

    // Sort alphabetically
    results.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    return results;
  }

  Future<void> toggleFavourite(String contactId, bool isFavourite) async {
    final db = await AppDatabase.instance;
    final existing = await db.query('contact_overrides', where: 'id = ?', whereArgs: [contactId]);
    if (existing.isEmpty) {
      await db.insert('contact_overrides', {
        'id': contactId,
        'isFavourite': isFavourite ? 1 : 0,
      });
    } else {
      await db.update('contact_overrides', {'isFavourite': isFavourite ? 1 : 0},
          where: 'id = ?', whereArgs: [contactId]);
    }
  }

  Future<void> updateContactCustomization(ContactModel contact) async {
    final db = await AppDatabase.instance;
    final existing = await db.query('contact_overrides', where: 'id = ?', whereArgs: [contact.id]);
    final data = contact.toMap();
    if (existing.isEmpty) {
      await db.insert('contact_overrides', data);
    } else {
      await db.update('contact_overrides', data, where: 'id = ?', whereArgs: [contact.id]);
    }
  }

  Future<bool> createContact({
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
  }) async {
    try {
      final newContact = Contact()
        ..name.first = firstName
        ..name.last = lastName
        ..phones = [Phone(phone)]
        ..emails = email != null && email.isNotEmpty ? [Email(email)] : [];
      await newContact.insert();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteContact(String contactId) async {
    try {
      final contact = await FlutterContacts.getContact(contactId);
      if (contact != null) {
        await contact.delete();
      }
      final db = await AppDatabase.instance;
      await db.delete('contact_overrides', where: 'id = ?', whereArgs: [contactId]);
      return true;
    } catch (_) {
      return false;
    }
  }

  List<ContactModel> _getDefaultMockContacts(Map<String, Map<String, dynamic>> overridesMap) {
    final mockList = [
      const ContactModel(
        id: 'contact_anurag',
        displayName: 'Anurag',
        phoneNumbers: ['+91 90123 45678', '+91 98765 43210'],
        emails: ['anurag@nothing.tech'],
        isFavourite: true,
        fontCategory: 'nothingDotMatrix',
        fontSize: 32,
        fontWeight: 600,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_aaryan',
        displayName: 'Aaryan',
        phoneNumbers: ['+91 98765 43210'],
        emails: ['aaryan@nothing.tech'],
        isFavourite: true,
        fontCategory: 'nothingDotMatrix',
        fontSize: 28,
        fontWeight: 600,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_abhishek',
        displayName: 'Abhishek',
        phoneNumbers: ['+91 91234 56789'],
        emails: ['abhishek@nothing.tech'],
        isFavourite: false,
        fontCategory: 'claudeSans',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_bhavesh',
        displayName: 'Bhavesh',
        phoneNumbers: ['+91 87654 32109'],
        emails: ['bhavesh@nothing.tech'],
        isFavourite: false,
        fontCategory: 'modernSans',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_kashish',
        displayName: 'Kashish',
        phoneNumbers: ['+91 99887 66554'],
        emails: ['kashish@nothing.tech'],
        isFavourite: false,
        fontCategory: 'minimalSans',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_karan',
        displayName: 'Karan',
        phoneNumbers: ['+91 77665 44332'],
        emails: ['karan@nothing.tech'],
        isFavourite: false,
        fontCategory: 'geometricSans',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_mom',
        displayName: 'Mom',
        phoneNumbers: ['+91 98765 00001'],
        emails: [],
        isFavourite: true,
        fontCategory: 'nothingDotMatrix',
        fontSize: 30,
        fontWeight: 600,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_rohit',
        displayName: 'Rohit',
        phoneNumbers: ['+91 98765 11111'],
        emails: ['rohit@nothing.tech'],
        isFavourite: false,
        fontCategory: 'modernSans',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
      const ContactModel(
        id: 'contact_udit',
        displayName: 'Udit',
        phoneNumbers: ['+91 98765 22222'],
        emails: ['udit@nothing.tech'],
        isFavourite: false,
        fontCategory: 'monospaced',
        fontSize: 28,
        fontWeight: 500,
        textColorValue: 0xFFFFFFFF,
      ),
    ];

    return mockList.map((contact) {
      final override = overridesMap[contact.id];
      if (override != null) {
        return contact.copyWith(
          isFavourite: (override['isFavourite'] as int? ?? (contact.isFavourite ? 1 : 0)) == 1,
          customWallpaperPath: override['customWallpaperPath'] as String?,
          fontCategory: override['fontCategory'] as String? ?? contact.fontCategory,
          fontSize: (override['fontSize'] as num?)?.toDouble() ?? contact.fontSize,
          fontWeight: override['fontWeight'] as int? ?? contact.fontWeight,
          textColorValue: override['textColorValue'] as int? ?? contact.textColorValue,
          avatarShape: override['avatarShape'] as String? ?? contact.avatarShape,
        );
      }
      return contact;
    }).toList();
  }
}
