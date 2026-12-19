import 'package:contacts_manager_app/features/contacts/domain/entities/coordinates_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'coordinates_dto.g.dart';

@JsonSerializable()
class CoordinatesDto {
    @JsonKey(name: "lat")
    double? lat;
    @JsonKey(name: "lng")
    double? lng;

    CoordinatesDto({
        this.lat,
        this.lng,
    });

    factory CoordinatesDto.fromJson(Map<String, dynamic> json) => _$CoordinatesDtoFromJson(json);

    Map<String, dynamic> toJson() => _$CoordinatesDtoToJson(this);
    CoordinatesEntity toEntity() {
      return CoordinatesEntity(
        lat: lat,
        lng: lng,
      );
    }
}