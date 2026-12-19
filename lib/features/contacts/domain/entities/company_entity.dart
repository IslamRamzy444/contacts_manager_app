import 'package:contacts_manager_app/features/contacts/domain/entities/address_entity.dart';

class CompanyEntity {
  String? department;
  String? name;
  String? title;
  AddressEntity? address;

  CompanyEntity({
    this.department,
    this.name,
    this.title,
    this.address,
  });
}