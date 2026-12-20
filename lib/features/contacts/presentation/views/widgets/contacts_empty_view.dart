import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Shown when there is nothing to list: no contacts at all, or no match for
/// the current search. It stays pull-to-refresh friendly.
class ContactsEmptyView extends StatelessWidget {
  final String query;
  final Future<void> Function() onRefresh;

  const ContactsEmptyView({
    super.key,
    required this.query,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final textTheme = Theme.of(context).textTheme;
    final isSearching = query.isNotEmpty;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 0.08 * width),
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(0.05 * width),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.of(context).primaryLightColor,
                      ),
                      child: Icon(
                        isSearching
                            ? Icons.search_off_rounded
                            : Icons.people_outline_rounded,
                        size: 0.12 * width,
                        color: AppColors.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 0.03 * height),
                    Text(
                      isSearching
                          ? UiConstants.emptySearchTitle
                          : UiConstants.emptyContactsTitle,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: 0.01 * height),
                    Text(
                      isSearching
                          ? UiConstants.emptySearchMessage(query)
                          : UiConstants.emptyContactsMessage,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
