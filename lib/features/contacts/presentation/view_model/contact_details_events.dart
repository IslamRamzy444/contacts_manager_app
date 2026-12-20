sealed class ContactDetailsEvents {}

/// Loads (or retries loading) one contact.
class LoadContactDetailsEvent extends ContactDetailsEvents {
  final int contactId;

  LoadContactDetailsEvent(this.contactId);
}

/// The user confirmed the delete dialog for the contact being shown.
class DeleteContactDetailsEvent extends ContactDetailsEvents {}
