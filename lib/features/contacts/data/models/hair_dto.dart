import 'package:contacts_manager_app/features/contacts/domain/entities/hair_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'hair_dto.g.dart';

@JsonSerializable()
class HairDto {
    @JsonKey(name: "color")
    String? color;
    @JsonKey(name: "type")
    String? type;

    HairDto({
        this.color,
        this.type,
    });

    factory HairDto.fromJson(Map<String, dynamic> json) => _$HairDtoFromJson(json);

    Map<String, dynamic> toJson() => _$HairDtoToJson(this);
    HairEntity toEntity() {
      return HairEntity(
        color: color,
        type: type,
      );
    }
}