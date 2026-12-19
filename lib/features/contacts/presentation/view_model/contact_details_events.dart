sealed class ContactDetailsEvents {}

/// Loads (or retries loading) one contact.
class LoadContactDetailsEvent extends ContactDetailsEvents {
  final int contactId;

  LoadContactDetailsEvent(this.contactId);
}
