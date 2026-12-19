import 'package:contacts_manager_app/features/contacts/domain/entities/crypto_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'crypto_dto.g.dart';
@JsonSerializable()
class CryptoDto {
    @JsonKey(name: "coin")
    String? coin;
    @JsonKey(name: "wallet")
    String? wallet;
    @JsonKey(name: "network")
    String? network;

    CryptoDto({
        this.coin,
        this.wallet,
        this.network,
    });

    factory CryptoDto.fromJson(Map<String, dynamic> json) => _$CryptoDtoFromJson(json);

    Map<String, dynamic> toJson() => _$CryptoDtoToJson(this);
    CryptoEntity toEntity() {
      return CryptoEntity(
        coin: coin,
        wallet: wallet,
        network: network,
      );
    }
}