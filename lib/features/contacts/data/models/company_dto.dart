import 'package:contacts_manager_app/features/contacts/data/models/address_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/company_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'company_dto.g.dart';

@JsonSerializable()
class CompanyDto {
    @JsonKey(name: "department")
    String? department;
    @JsonKey(name: "name")
    String? name;
    @JsonKey(name: "title")
    String? title;
    @JsonKey(name: "address")
    AddressDto? address;

    CompanyDto({
        this.department,
        this.name,
        this.title,
        this.address,
    });

    factory CompanyDto.fromJson(Map<String, dynamic> json) => _$CompanyDtoFromJson(json);

    Map<String, dynamic> toJson() => _$CompanyDtoToJson(this);
    CompanyEntity toEntity() {
      return CompanyEntity(
        department: department,
        name: name,
        title: title,
        address: address?.toEntity(),
      );
    }
}