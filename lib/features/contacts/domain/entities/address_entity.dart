import 'package:contacts_manager_app/features/contacts/domain/entities/coordinates_entity.dart';

class AddressEntity {
  String? address;
  String? city;
  String? state;
  String? stateCode;
  String? postalCode;
  CoordinatesEntity? coordinates;
  String? country;
  AddressEntity({
    this.address,
    this.city,
    this.state,
    this.stateCode,
    this.postalCode,
    this.coordinates,
    this.country,
  });
}