import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/create_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/update_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_form_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contact_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
class MockCreate extends Mock implements CreateContactUseCase {}
class MockUpdate extends Mock implements UpdateContactUseCase {}
void main() {
  testWidgets('empty contact form rejects save', (tester) async {
    final create = MockCreate();
    final update = MockUpdate();
    await tester.pumpWidget(MaterialApp(home: BlocProvider(create: (_) => ContactFormViewModel(create, update), child: const ContactFormView())));
    final save = find.text(UiConstants.saveContact);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text(UiConstants.requiredField), findsNWidgets(3));
    verifyZeroInteractions(create);
    verifyZeroInteractions(update);
  });
}
