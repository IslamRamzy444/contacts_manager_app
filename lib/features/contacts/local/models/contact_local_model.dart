import 'dart:convert';

import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/local/models/sync_status.dart';

/// What is actually stored in the Hive box for one contact: the API model
/// plus its sync status, serialised as a JSON string (no Hive adapters, so
/// no extra code generation and a schema that is easy to evolve).
class ContactLocalModel {
  final UserDto user;
  final SyncStatus syncStatus;

  const ContactLocalModel({
    required this.user,
    this.syncStatus = SyncStatus.synced,
  });

  factory ContactLocalModel.fromJsonString(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return ContactLocalModel(
      user: UserDto.fromJson(map['user'] as Map<String, dynamic>),
      syncStatus: SyncStatus.fromName(map['syncStatus'] as String?),
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'syncStatus': syncStatus.name,
      'user': user.toJson(),
    });
  }
}
