import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

class GetContactsEntity {
  List<UserEntity>? users;
  int? total;
  int? skip;
  int? limit;

  /// true when this page was read from the local database because the
  /// network could not be reached (or was not asked).
  bool isFromCache;
  GetContactsEntity({
    this.users,
    this.total,
    this.skip,
    this.limit,
    this.isFromCache = false,
  });
}