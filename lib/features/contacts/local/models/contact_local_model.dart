import 'dart:convert';

import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/local/models/sync_status.dart';

/// What is actually stored in the Hive box for one contact: the API model
/// plus its sync status, serialised as a JSON string (no Hive adapters, so
/// no extra code generation and a schema that is easy to evolve).
///
/// A deleted contact is kept as a "tombstone" ([isDeleted]) instead of being
/// removed: the server never really deletes it (and may be offline when the
/// user does), so without the tombstone the next refresh would bring it back.
class ContactLocalModel {
  final UserDto user;
  final SyncStatus syncStatus;
  final bool isDeleted;
  final bool isLocallyModified;

  const ContactLocalModel({
    required this.user,
    this.syncStatus = SyncStatus.synced,
    this.isDeleted = false,
    this.isLocallyModified = false,
  });

  ContactLocalModel copyWith({SyncStatus? syncStatus, bool? isDeleted, bool? isLocallyModified}) {
    return ContactLocalModel(
      user: user,
      isLocallyModified: isLocallyModified ?? this.isLocallyModified,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  factory ContactLocalModel.fromJsonString(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return ContactLocalModel(
      user: UserDto.fromJson(map['user'] as Map<String, dynamic>),
      syncStatus: SyncStatus.fromName(map['syncStatus'] as String?),
      isLocallyModified: map['isLocallyModified'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'syncStatus': syncStatus.name,
      'isDeleted': isDeleted,
      'isLocallyModified': isLocallyModified,
      'user': user.toJson(),
    });
  }
}
