import 'package:contacts_manager_app/features/contacts/data/models/coordinates_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/address_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'address_dto.g.dart';
@JsonSerializable()
class AddressDto {
    @JsonKey(name: "address")
    String? address;
    @JsonKey(name: "city")
    String? city;
    @JsonKey(name: "state")
    String? state;
    @JsonKey(name: "stateCode")
    String? stateCode;
    @JsonKey(name: "postalCode")
    String? postalCode;
    @JsonKey(name: "coordinates")
    CoordinatesDto? coordinates;
    @JsonKey(name: "country")
    String? country;

    AddressDto({
        this.address,
        this.city,
        this.state,
        this.stateCode,
        this.postalCode,
        this.coordinates,
        this.country,
    });

    factory AddressDto.fromJson(Map<String, dynamic> json) => _$AddressDtoFromJson(json);

    Map<String, dynamic> toJson() => _$AddressDtoToJson(this);
    AddressEntity toEntity() {
      return AddressEntity(
        address: address,
        city: city,
        state: state,
        stateCode: stateCode,
        postalCode: postalCode,
        coordinates: coordinates?.toEntity(),
        country: country,
      );
    }
}