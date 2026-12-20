import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

UserDto buildUserDto(
  int id, {
  String? firstName,
  String? lastName,
  String? email,
  String? phone,
}) {
  return UserDto(
    id: id,
    firstName: firstName ?? 'First$id',
    lastName: lastName ?? 'Last$id',
    email: email ?? 'user$id@example.com',
    phone: phone ?? '+1 555 000 $id',
  );
}

List<UserDto> buildUserDtos(int startId, int count) {
  return List.generate(count, (index) => buildUserDto(startId + index));
}

UserEntity buildUserEntity(
  int id, {
  String? firstName,
  String? lastName,
  String? email,
  String? phone,
}) {
  return UserEntity(
    id: id,
    firstName: firstName ?? 'First$id',
    lastName: lastName ?? 'Last$id',
    email: email ?? 'user$id@example.com',
    phone: phone ?? '+1 555 000 $id',
  );
}

List<UserEntity> buildUserEntities(int startId, int count) {
  return List.generate(count, (index) => buildUserEntity(startId + index));
}

GetContactsEntity buildPage(
  List<UserEntity> users, {
  required int total,
  int skip = 0,
  int limit = 20,
  bool isFromCache = false,
}) {
  return GetContactsEntity(
    users: users,
    total: total,
    skip: skip,
    limit: limit,
    isFromCache: isFromCache,
  );
}

GetContactsResponse buildResponse(
  List<UserDto> users, {
  required int total,
  int skip = 0,
  int limit = 20,
}) {
  return GetContactsResponse(
    users: users,
    total: total,
    skip: skip,
    limit: limit,
  );
}
