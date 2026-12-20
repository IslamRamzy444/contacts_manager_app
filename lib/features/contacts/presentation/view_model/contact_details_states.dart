import 'package:contacts_manager_app/config/base_state/base_state.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

class ContactDetailsStates {
  final BaseState<UserEntity> detailsState;

  /// The error is caused by missing connectivity (the contact was never saved
  /// on this device and the server could not be reached).
  final bool isNetworkError;

  /// The delete request is being written to the device.
  final bool isDeleting;

  /// The contact is deleted (hidden locally and queued for the server).
  final bool isDeleted;

  /// Counts failed delete attempts, so the screen can react to each one once.
  final int deleteFailureCount;

  ContactDetailsStates({
    BaseState<UserEntity>? detailsState,
    this.isNetworkError = false,
    this.isDeleting = false,
    this.isDeleted = false,
    this.deleteFailureCount = 0,
  }) : detailsState = detailsState ?? BaseState<UserEntity>(isLoading: true);

  ContactDetailsStates copyWith({
    BaseState<UserEntity>? detailsState,
    bool? isNetworkError,
    bool? isDeleting,
    bool? isDeleted,
    int? deleteFailureCount,
  }) {
    return ContactDetailsStates(
      detailsState: detailsState ?? this.detailsState,
      isNetworkError: isNetworkError ?? this.isNetworkError,
      isDeleting: isDeleting ?? this.isDeleting,
      isDeleted: isDeleted ?? this.isDeleted,
      deleteFailureCount: deleteFailureCount ?? this.deleteFailureCount,
    );
  }
}
