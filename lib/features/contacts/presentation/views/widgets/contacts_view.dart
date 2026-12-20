import 'package:contacts_manager_app/core/providers/theme_view_model.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_states.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_states.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_empty_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_error_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_list_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_search_bar.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_status_bar.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/sync_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The contacts page. Expects a [ContactsViewModel] above it in the tree
/// (provided by `ContactsScreen`, or by a test).
class ContactsView extends StatelessWidget {
  const ContactsView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final viewModel = context.read<ContactsViewModel>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(tooltip: UiConstants.addContactTooltip, child: const Icon(Icons.add), onPressed: () async { final result = await context.push<UserEntity>(AppRoutes.createContact); if (context.mounted && result != null) viewModel.doIntent(LoadContactsEvent()); }),
      appBar: AppBar(
        actions: [
          BlocBuilder<ThemeViewModel, ThemeMode>(
            builder: (context, mode) => IconButton(
              tooltip: mode == ThemeMode.dark
                  ? UiConstants.switchToLight : UiConstants.switchToDark,
              icon: Icon(mode == ThemeMode.dark
                  ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              onPressed: () async {
                final saved = await context.read<ThemeViewModel>().toggleTheme();
                if (!saved && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(UiConstants.themeSaveFailed),
                  ));
                }
              },
            ),
          ),
        ],
        title: Text(
          UiConstants.contactsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                0.04 * width,
                0.015 * height,
                0.04 * width,
                0.01 * height,
              ),
              child: ContactsSearchBar(
                onChanged: (query) =>
                    viewModel.doIntent(SearchQueryChangedEvent(query)),
              ),
            ),
            BlocBuilder<ContactsViewModel, ContactsStates>(
              builder: (context, state) {
                return ContactsStatusBar(
                  isRefreshing: state.isRefreshing && !state.isInitialLoading,
                  syncFailed: state.syncFailed && !state.isRefreshing,
                );
              },
            ),
            BlocBuilder<SyncStatusViewModel, SyncStatusStates>(
              builder: (context, state) {
                return SyncStatusBanner(
                  pendingCount: state.pendingCount,
                  failedCount: state.failedCount,
                  onRetry: () => context.read<SyncStatusViewModel>().doIntent(
                    RetrySyncEvent(),
                  ),
                );
              },
            ),
            Expanded(
              child: BlocBuilder<ContactsViewModel, ContactsStates>(
                builder: (context, state) {
                  if (state.isInitialLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.hasFullScreenError) {
                    return ContactsErrorView(
                      isNetworkError: state.isNetworkError,
                      message: state.contactsState.errorMessage!,
                      onRetry: () => viewModel.doIntent(LoadContactsEvent()),
                    );
                  }
                  if (state.isEmpty) {
                    return ContactsEmptyView(
                      query: state.query,
                      onRefresh: () =>
                          viewModel.doIntent(RefreshContactsEvent()),
                    );
                  }
                  return ContactsListView(
                    contacts: state.contacts,
                    isLoadingMore: state.isLoadingMore,
                    loadMoreErrorMessage: state.loadMoreErrorMessage,
                    onRefresh: () =>
                        viewModel.doIntent(RefreshContactsEvent()),
                    onLoadMore: () =>
                        viewModel.doIntent(LoadMoreContactsEvent()),
                    onRetryLoadMore: () => viewModel.doIntent(
                      LoadMoreContactsEvent(isRetry: true),
                    ),
                    onContactTap: (contact) =>
                        _openDetails(context, viewModel, contact.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The details page pops with the id of the contact when it was deleted
  /// there; its row is then removed from the list at once.
  Future<void> _openDetails(
    BuildContext context,
    ContactsViewModel viewModel,
    int? contactId,
  ) async {
    if (contactId == null) return;
    final deletedId = await context.push<int>(
      AppRoutes.contactDetailsPath(contactId),
    );
    if (deletedId == null) { if (context.mounted) viewModel.doIntent(LoadContactsEvent()); return; }
    viewModel.doIntent(ContactDeletedEvent(deletedId));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(UiConstants.contactDeleted)),
      );
    }
  }
}
