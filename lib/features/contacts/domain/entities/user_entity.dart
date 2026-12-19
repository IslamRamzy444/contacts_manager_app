import 'package:contacts_manager_app/features/contacts/domain/entities/address_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/bank_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/company_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/crypto_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/hair_entity.dart';

class UserEntity {
  int? id;
  String? firstName;
  String? lastName;
  String? maidenName;
  int? age;
  String? gender;
  String? email;
  String? phone;
  String? username;
  String? password;
  String? birthDate;
  String? image;
  String? bloodGroup;
  double? height;
  double? weight;
  String? eyeColor;
  HairEntity? hair;
  String? ip;
  AddressEntity? address;
  String? macAddress;
  String? university;
  BankEntity? bank;
  CompanyEntity? company;
  String? ein;
  String? ssn;
  String? userAgent;
  CryptoEntity? crypto;
  String? role;
  UserEntity({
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
    this.role
  });

  /// "First Last" built from whichever parts exist. Empty when both are missing.
  String get fullName => [firstName, lastName]
      .map((part) => part?.trim() ?? '')
      .where((part) => part.isNotEmpty)
      .join(' ');

  /// Up to two upper-case letters used by the avatar fallback.
  String get initials {
    final parts = [firstName, lastName]
        .map((part) => part?.trim() ?? '')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    return parts
        .take(2)
        .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
        .join();
  }
}
