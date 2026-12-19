import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_states.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_empty_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_error_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_list_view.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_search_bar.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_status_bar.dart';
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
      appBar: AppBar(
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
                    onContactTap: (contact) {
                      final id = contact.id;
                      if (id != null) {
                        context.push(AppRoutes.contactDetailsPath(id));
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
