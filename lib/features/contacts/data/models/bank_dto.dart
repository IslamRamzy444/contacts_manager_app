import 'package:contacts_manager_app/features/contacts/domain/entities/bank_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'bank_dto.g.dart';

@JsonSerializable()
class BankDto {
    @JsonKey(name: "cardExpire")
    String? cardExpire;
    @JsonKey(name: "cardNumber")
    String? cardNumber;
    @JsonKey(name: "cardType")
    String? cardType;
    @JsonKey(name: "currency")
    String? currency;
    @JsonKey(name: "iban")
    String? iban;

    BankDto({
        this.cardExpire,
        this.cardNumber,
        this.cardType,
        this.currency,
        this.iban,
    });

    factory BankDto.fromJson(Map<String, dynamic> json) => _$BankDtoFromJson(json);

    Map<String, dynamic> toJson() => _$BankDtoToJson(this);
    BankEntity toEntity() {
      return BankEntity(
        cardExpire: cardExpire,
        cardNumber: cardNumber,
        cardType: cardType,
        currency: currency,
        iban: iban,
      );
    }
}