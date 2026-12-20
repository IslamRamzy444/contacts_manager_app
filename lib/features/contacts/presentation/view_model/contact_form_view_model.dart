import 'package:contacts_manager_app/features/contacts/domain/use_cases/update_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/create_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact_input_entity.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum ContactFormStatus { initial, saving, success, failure }
class ContactFormState {
 final ContactFormStatus status;
 final UserEntity? contact;
 const ContactFormState(this.status, [this.contact]);
}
class SaveContactEvent {
 final int? id;
 final ContactInputEntity input;
 const SaveContactEvent(this.id, this.input);
}
@injectable
class ContactFormViewModel extends Cubit<ContactFormState> {
 final CreateContactUseCase _create;
 final UpdateContactUseCase _update;
 ContactFormViewModel(this._create, this._update): super(const ContactFormState(ContactFormStatus.initial));
 Future<void> doIntent(SaveContactEvent event) async {
  if (state.status == ContactFormStatus.saving || state.status == ContactFormStatus.success) return;
  emit(const ContactFormState(ContactFormStatus.saving));
  try {
   final result = event.id == null ? await _create(event.input) : await _update(event.id!, event.input);
   if (isClosed) return;
   if (result case SuccessResponse<UserEntity>(:final data)) { emit(ContactFormState(ContactFormStatus.success, data)); }
   else { emit(const ContactFormState(ContactFormStatus.failure)); }
  } catch (_) { if (!isClosed) emit(const ContactFormState(ContactFormStatus.failure)); }
 }
}
