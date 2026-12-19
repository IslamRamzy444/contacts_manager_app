import 'package:contacts_manager_app/config/base_state/base_state.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

class ContactDetailsStates {
  final BaseState<UserEntity> detailsState;

  /// The error is caused by missing connectivity (the contact was never saved
  /// on this device and the server could not be reached).
  final bool isNetworkError;

  ContactDetailsStates({
    BaseState<UserEntity>? detailsState,
    this.isNetworkError = false,
  }) : detailsState = detailsState ?? BaseState<UserEntity>(isLoading: true);

  ContactDetailsStates copyWith({
    BaseState<UserEntity>? detailsState,
    bool? isNetworkError,
  }) {
    return ContactDetailsStates(
      detailsState: detailsState ?? this.detailsState,
      isNetworkError: isNetworkError ?? this.isNetworkError,
    );
  }
}
