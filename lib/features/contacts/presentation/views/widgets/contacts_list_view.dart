import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_card.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_list_footer.dart';
import 'package:flutter/material.dart';

/// The loaded list: pull-to-refresh, infinite scroll and a footer that shows
/// the "loading more" spinner or the retry button.
class ContactsListView extends StatelessWidget {
  final List<UserEntity> contacts;
  final bool isLoadingMore;
  final String? loadMoreErrorMessage;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final VoidCallback onRetryLoadMore;
  final ValueChanged<UserEntity> onContactTap;

  const ContactsListView({
    super.key,
    required this.contacts,
    required this.isLoadingMore,
    required this.loadMoreErrorMessage,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onRetryLoadMore,
    required this.onContactTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final hasFooter = isLoadingMore || loadMoreErrorMessage != null;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          final isTopLevelList = notification.depth == 0;
          final isScrolling =
              notification is ScrollUpdateNotification ||
              notification is ScrollEndNotification;
          if (isTopLevelList &&
              isScrolling &&
              notification.metrics.extentAfter < 0.4 * height) {
            onLoadMore();
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: 0.04 * width,
            vertical: 0.015 * height,
          ),
          itemCount: contacts.length + (hasFooter ? 1 : 0),
          separatorBuilder: (context, index) => SizedBox(height: 0.012 * height),
          itemBuilder: (context, index) {
            if (index >= contacts.length) {
              return ContactsListFooter(
                isLoadingMore: isLoadingMore,
                errorMessage: loadMoreErrorMessage,
                onRetry: onRetryLoadMore,
              );
            }
            final contact = contacts[index];
            return ContactCard(
              contact: contact,
              onTap: () => onContactTap(contact),
            );
          },
        ),
      ),
    );
  }
}
