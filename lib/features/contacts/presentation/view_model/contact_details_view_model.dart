import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/base_state/base_state.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/delete_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_contact_by_id_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ContactDetailsViewModel extends Cubit<ContactDetailsStates> {
  final GetContactByIdUseCase _getContactByIdUseCase;
  final DeleteContactUseCase _deleteContactUseCase;

  ContactDetailsViewModel(
    this._getContactByIdUseCase,
    this._deleteContactUseCase,
  ) : super(ContactDetailsStates());

  Future<void> doIntent(ContactDetailsEvents event) async {
    switch (event) {
      case LoadContactDetailsEvent():
        await _load(event.contactId);
      case DeleteContactDetailsEvent():
        await _delete();
    }
  }

  Future<void> _delete() async {
    final contactId = state.detailsState.data?.id;
    // Ignores a second tap while the first one is still being written.
    if (contactId == null || state.isDeleting || state.isDeleted) return;

    emit(state.copyWith(isDeleting: true));
    final response = await _deleteContactUseCase.call(contactId);
    if (isClosed) return;

    switch (response) {
      case SuccessResponse<void>():
        emit(state.copyWith(isDeleting: false, isDeleted: true));
      case ErrorResponse<void>():
        emit(
          state.copyWith(
            isDeleting: false,
            deleteFailureCount: state.deleteFailureCount + 1,
          ),
        );
    }
  }

  Future<void> _load(int contactId) async {
    emit(
      ContactDetailsStates(
        detailsState: BaseState<UserEntity>(isLoading: true),
      ),
    );

    final response = await _getContactByIdUseCase.call(contactId);
    if (isClosed) return;

    switch (response) {
      case SuccessResponse<UserEntity>():
        emit(
          ContactDetailsStates(
            detailsState: BaseState<UserEntity>(
              isLoading: false,
              data: response.data,
            ),
          ),
        );
      case ErrorResponse<UserEntity>():
        final error = response.error;
        emit(
          ContactDetailsStates(
            detailsState: BaseState<UserEntity>(
              isLoading: false,
              errorMessage: error.message,
            ),
            isNetworkError: error is RemoteException && error.isNetworkError,
          ),
        );
    }
  }
}
