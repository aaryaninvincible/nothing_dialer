import 'dart:typed_data';

class ContactModel {
  final String id;
  final String displayName;
  final List<String> phoneNumbers;
  final List<String> emails;
  final Uint8List? photo;
  final bool isFavourite;
  final String? customWallpaperPath;
  final String fontCategory;
  final double fontSize;
  final int fontWeight;
  final int textColorValue;
  final String avatarShape; // 'circle', 'square', 'full'

  const ContactModel({
    required this.id,
    required this.displayName,
    required this.phoneNumbers,
    this.emails = const [],
    this.photo,
    this.isFavourite = false,
    this.customWallpaperPath,
    this.fontCategory = 'nothingDotMatrix',
    this.fontSize = 28,
    this.fontWeight = 600,
    this.textColorValue = 0xFFFFFFFF,
    this.avatarShape = 'circle',
  });

  String get primaryPhone => phoneNumbers.isNotEmpty ? phoneNumbers.first : '';

  ContactModel copyWith({
    String? id,
    String? displayName,
    List<String>? phoneNumbers,
    List<String>? emails,
    Uint8List? photo,
    bool? isFavourite,
    String? customWallpaperPath,
    String? fontCategory,
    double? fontSize,
    int? fontWeight,
    int? textColorValue,
    String? avatarShape,
  }) {
    return ContactModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      phoneNumbers: phoneNumbers ?? this.phoneNumbers,
      emails: emails ?? this.emails,
      photo: photo ?? this.photo,
      isFavourite: isFavourite ?? this.isFavourite,
      customWallpaperPath: customWallpaperPath ?? this.customWallpaperPath,
      fontCategory: fontCategory ?? this.fontCategory,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      textColorValue: textColorValue ?? this.textColorValue,
      avatarShape: avatarShape ?? this.avatarShape,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'isFavourite': isFavourite ? 1 : 0,
      'customWallpaperPath': customWallpaperPath,
      'fontCategory': fontCategory,
      'fontSize': fontSize,
      'fontWeight': fontWeight,
      'textColorValue': textColorValue,
      'avatarShape': avatarShape,
    };
  }

  factory ContactModel.fromMap(Map<String, dynamic> map, {
    required String displayName,
    required List<String> phoneNumbers,
    List<String> emails = const [],
    Uint8List? photo,
  }) {
    return ContactModel(
      id: map['id'] as String,
      displayName: displayName,
      phoneNumbers: phoneNumbers,
      emails: emails,
      photo: photo,
      isFavourite: (map['isFavourite'] as int? ?? 0) == 1,
      customWallpaperPath: map['customWallpaperPath'] as String?,
      fontCategory: map['fontCategory'] as String? ?? 'nothingDotMatrix',
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 28.0,
      fontWeight: map['fontWeight'] as int? ?? 600,
      textColorValue: map['textColorValue'] as int? ?? 0xFFFFFFFF,
      avatarShape: map['avatarShape'] as String? ?? 'circle',
    );
  }
}
