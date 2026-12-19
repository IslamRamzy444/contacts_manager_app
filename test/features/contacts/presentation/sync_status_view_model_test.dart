import 'dart:async';

import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/sync_status_test_helpers.dart';

void main() {
  test('starts with nothing to report', () async {
    final viewModel = buildSyncStatusViewModel();
    addTearDown(viewModel.close);

    expect(viewModel.state.pendingCount, 0);
    expect(viewModel.state.failedCount, 0);
  });

  test('follows the sync summary', () async {
    final summaries = StreamController<SyncSummaryEntity>();
    final viewModel = buildSyncStatusViewModel(summaries: summaries.stream);
    addTearDown(viewModel.close);

    summaries.add(const SyncSummaryEntity(pendingCount: 2, failedCount: 1));
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.state.pendingCount, 2);
    expect(viewModel.state.failedCount, 1);
    await summaries.close();
  });

  test('retry asks the use case to try the failed changes again', () async {
    final retry = MockRetryFailedSyncUseCase();
    when(() => retry.call()).thenAnswer((_) async {});
    final viewModel = buildSyncStatusViewModel(retry: retry);
    addTearDown(viewModel.close);

    await viewModel.doIntent(RetrySyncEvent());

    verify(() => retry.call()).called(1);
  });
}
