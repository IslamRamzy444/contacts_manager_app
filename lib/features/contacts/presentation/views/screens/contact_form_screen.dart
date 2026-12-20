import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_form_view_model.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact_input_entity.dart';
import 'package:contacts_manager_app/core/utils/app_validators.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/config/di/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ContactFormScreen extends StatelessWidget {
 final UserEntity? contact;
 const ContactFormScreen({super.key, this.contact});
 @override
 Widget build(BuildContext context) => BlocProvider(create: (_) => getIt<ContactFormViewModel>(), child: ContactFormView(contact: contact));
}
class ContactFormView extends StatefulWidget {
 final UserEntity? contact;
 const ContactFormView({super.key, this.contact});
 @override
 State<ContactFormView> createState() => _ContactFormViewState();
}
class _ContactFormViewState extends State<ContactFormView> {
 final _key = GlobalKey<FormState>();
 late final _first = TextEditingController(text: widget.contact?.firstName);
 late final _last = TextEditingController(text: widget.contact?.lastName);
 late final _email = TextEditingController(text: widget.contact?.email);
 late final _phone = TextEditingController(text: widget.contact?.phone);
 @override
 void dispose() { _first.dispose(); _last.dispose(); _email.dispose(); _phone.dispose(); super.dispose(); }
 @override
 Widget build(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return BlocConsumer<ContactFormViewModel, ContactFormState>(
   listener: (context, state) {
    if (state.status == ContactFormStatus.success) context.pop(state.contact);
    if (state.status == ContactFormStatus.failure) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(UiConstants.contactSaveFailed)));
   },
   builder: (context, state) {
    final busy = state.status == ContactFormStatus.saving;
    Widget field(String label, TextEditingController controller, String? Function(String?)? validator, TextInputType type) => Padding(
      padding: EdgeInsets.only(bottom: size.height * .02),
      child: TextFormField(controller: controller, enabled: !busy, validator: validator, keyboardType: type, decoration: InputDecoration(labelText: label)));
    return Scaffold(appBar: AppBar(title: Text(widget.contact == null ? UiConstants.createContactTitle : UiConstants.editContactTitle)),
      body: SafeArea(child: SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: size.width * .05, vertical: size.height * .02), child: Form(key: _key, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
       field(UiConstants.firstNameLabel, _first, AppValidators.validateName, TextInputType.name),
       field(UiConstants.lastNameLabel, _last, null, TextInputType.name),
       field(UiConstants.emailLabel, _email, AppValidators.validateEmail, TextInputType.emailAddress),
       field(UiConstants.phoneLabel, _phone, AppValidators.validatePhone, TextInputType.phone),
       ElevatedButton(onPressed: busy ? null : () { if (!_key.currentState!.validate()) return; FocusScope.of(context).unfocus(); context.read<ContactFormViewModel>().doIntent(SaveContactEvent(widget.contact?.id, ContactInputEntity(firstName: _first.text, lastName: _last.text, email: _email.text, phone: _phone.text))); }, child: busy ? const CircularProgressIndicator() : const Text(UiConstants.saveContact)),
      ])))));
   });
 }
}
