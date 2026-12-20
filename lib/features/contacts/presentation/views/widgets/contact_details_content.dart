import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_details_header.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_details_section.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_detail_item.dart';
import 'package:flutter/material.dart';

/// Header plus one section per group of information. Fields the contact does
/// not have are simply left out, and a section without any field disappears.
class ContactDetailsContent extends StatelessWidget {
  final UserEntity contact;

  const ContactDetailsContent({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final address = contact.address;
    final company = contact.company;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 0.04 * width,
        vertical: 0.02 * height,
      ),
      child: Column(
        children: [
          ContactDetailsHeader(
            name: contact.fullName,
            subtitle: _joinNonEmpty([company?.title, company?.name], ' · '),
            imageUrl: contact.image,
            initials: contact.initials,
          ),
          SizedBox(height: 0.025 * height),
          ContactDetailsSection(
            title: UiConstants.contactSection,
            items: [
              ContactDetailItem(
                icon: Icons.mail_outline_rounded,
                label: UiConstants.emailLabel,
                value: contact.email,
              ),
              ContactDetailItem(
                icon: Icons.phone_outlined,
                label: UiConstants.phoneLabel,
                value: contact.phone,
              ),
            ],
          ),
          ContactDetailsSection(
            title: UiConstants.personalSection,
            items: [
              ContactDetailItem(
                icon: Icons.cake_outlined,
                label: UiConstants.ageLabel,
                value: contact.age?.toString(),
              ),
              ContactDetailItem(
                icon: Icons.person_outline_rounded,
                label: UiConstants.genderLabel,
                value: contact.gender,
              ),
              ContactDetailItem(
                icon: Icons.event_outlined,
                label: UiConstants.birthDateLabel,
                value: contact.birthDate,
              ),
            ],
          ),
          ContactDetailsSection(
            title: UiConstants.addressSection,
            items: [
              ContactDetailItem(
                icon: Icons.home_outlined,
                label: UiConstants.streetLabel,
                value: address?.address,
              ),
              ContactDetailItem(
                icon: Icons.location_city_outlined,
                label: UiConstants.cityLabel,
                value: address?.city,
              ),
              ContactDetailItem(
                icon: Icons.map_outlined,
                label: UiConstants.stateLabel,
                value: address?.state,
              ),
              ContactDetailItem(
                icon: Icons.markunread_mailbox_outlined,
                label: UiConstants.postalCodeLabel,
                value: address?.postalCode,
              ),
              ContactDetailItem(
                icon: Icons.public_rounded,
                label: UiConstants.countryLabel,
                value: address?.country,
              ),
            ],
          ),
          ContactDetailsSection(
            title: UiConstants.workSection,
            items: [
              ContactDetailItem(
                icon: Icons.business_outlined,
                label: UiConstants.companyLabel,
                value: company?.name,
              ),
              ContactDetailItem(
                icon: Icons.work_outline_rounded,
                label: UiConstants.jobTitleLabel,
                value: company?.title,
              ),
              ContactDetailItem(
                icon: Icons.groups_outlined,
                label: UiConstants.departmentLabel,
                value: company?.department,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _joinNonEmpty(List<String?> parts, String separator) {
    return parts
        .map((part) => part?.trim() ?? '')
        .where((part) => part.isNotEmpty)
        .join(separator);
  }
}
