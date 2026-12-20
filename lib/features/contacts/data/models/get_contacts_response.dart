import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_contacts_response.g.dart';
@JsonSerializable()
class GetContactsResponse {
    @JsonKey(name: "users")
    List<UserDto>? users;
    @JsonKey(name: "total")
    int? total;
    @JsonKey(name: "skip")
    int? skip;
    @JsonKey(name: "limit")
    int? limit;

    GetContactsResponse({
        this.users,
        this.total,
        this.skip,
        this.limit,
    });

    factory GetContactsResponse.fromJson(Map<String, dynamic> json) => _$GetContactsResponseFromJson(json);

    Map<String, dynamic> toJson() => _$GetContactsResponseToJson(this);
    GetContactsEntity toEntity() {
      return GetContactsEntity(
        users: users?.map((user) => user.toEntity()).toList(),
        total: total,
        skip: skip,
        limit: limit,
      );
    }
}