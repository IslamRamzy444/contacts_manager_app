import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/sync_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBanner(
    WidgetTester tester, {
    required int pending,
    required int failed,
    VoidCallback? onRetry,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SyncStatusBanner(
            pendingCount: pending,
            failedCount: failed,
            onRetry: onRetry ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('shows nothing when nothing is queued', (tester) async {
    await pumpBanner(tester, pending: 0, failed: 0);

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('tells the user how many changes are waiting', (tester) async {
    await pumpBanner(tester, pending: 1, failed: 0);
    expect(find.text(UiConstants.pendingChanges(1)), findsOneWidget);
    expect(find.text(UiConstants.retry), findsNothing);

    await pumpBanner(tester, pending: 3, failed: 0);
    expect(find.text('3 changes waiting to sync'), findsOneWidget);
  });

  testWidgets('failures take priority and offer a retry', (tester) async {
    var retried = 0;
    await pumpBanner(
      tester,
      pending: 2,
      failed: 1,
      onRetry: () => retried++,
    );

    expect(find.text(UiConstants.failedChanges(1)), findsOneWidget);
    expect(find.text(UiConstants.pendingChanges(2)), findsNothing);

    await tester.tap(find.text(UiConstants.retry));
    expect(retried, 1);
  });
}
