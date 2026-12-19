import 'package:contacts_manager_app/features/contacts/data/models/address_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/bank_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/company_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/crypto_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/hair_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_dto.g.dart';

@JsonSerializable()
class UserDto {
    @JsonKey(name: "id")
    int? id;
    @JsonKey(name: "firstName")
    String? firstName;
    @JsonKey(name: "lastName")
    String? lastName;
    @JsonKey(name: "maidenName")
    String? maidenName;
    @JsonKey(name: "age")
    int? age;
    @JsonKey(name: "gender")
    String? gender;
    @JsonKey(name: "email")
    String? email;
    @JsonKey(name: "phone")
    String? phone;
    @JsonKey(name: "username")
    String? username;
    @JsonKey(name: "password")
    String? password;
    @JsonKey(name: "birthDate")
    String? birthDate;
    @JsonKey(name: "image")
    String? image;
    @JsonKey(name: "bloodGroup")
    String? bloodGroup;
    @JsonKey(name: "height")
    double? height;
    @JsonKey(name: "weight")
    double? weight;
    @JsonKey(name: "eyeColor")
    String? eyeColor;
    @JsonKey(name: "hair")
    HairDto? hair;
    @JsonKey(name: "ip")
    String? ip;
    @JsonKey(name: "address")
    AddressDto? address;
    @JsonKey(name: "macAddress")
    String? macAddress;
    @JsonKey(name: "university")
    String? university;
    @JsonKey(name: "bank")
    BankDto? bank;
    @JsonKey(name: "company")
    CompanyDto? company;
    @JsonKey(name: "ein")
    String? ein;
    @JsonKey(name: "ssn")
    String? ssn;
    @JsonKey(name: "userAgent")
    String? userAgent;
    @JsonKey(name: "crypto")
    CryptoDto? crypto;
    @JsonKey(name: "role")
    String? role;

    UserDto({
        this.id,
        this.firstName,
        this.lastName,
        this.maidenName,
        this.age,
        this.gender,
        this.email,
        this.phone,
        this.username,
        this.password,
        this.birthDate,
        this.image,
        this.bloodGroup,
        this.height,
        this.weight,
        this.eyeColor,
        this.hair,
        this.ip,
        this.address,
        this.macAddress,
        this.university,
        this.bank,
        this.company,
        this.ein,
        this.ssn,
        this.userAgent,
        this.crypto,
        this.role,
    });

    factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

    Map<String, dynamic> toJson() => _$UserDtoToJson(this);
    UserEntity toEntity() {
      return UserEntity(
        id: id,
        firstName: firstName,
        lastName: lastName,
        maidenName: maidenName,
        age: age,
        gender: gender,
        email: email,
        phone: phone,
        username: username,
        password: password,
        birthDate: birthDate,
        image: image,
        bloodGroup: bloodGroup,
        height: height,
        weight: weight,
        eyeColor: eyeColor,
        hair: hair?.toEntity(),
        ip: ip,
        address: address?.toEntity(),
        macAddress: macAddress,
        university: university,
        bank: bank?.toEntity(),
        company: company?.toEntity(),
        ein: ein,
        ssn: ssn,
        userAgent: userAgent,
        crypto: crypto?.toEntity(),
        role: role,
      );
    }
}