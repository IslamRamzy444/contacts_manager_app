import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/constants/hive_boxes.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/sync_queue_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: SyncQueueLocalDataSourceContract)
class SyncQueueLocalDataSourceImpl implements SyncQueueLocalDataSourceContract {
  final Box<String> _box;

  SyncQueueLocalDataSourceImpl(@Named(HiveBoxes.syncQueue) this._box);

  // The box is keyed by contact id: one operation per contact.
  String _key(int contactId) => contactId.toString();

  @override
  Future<BaseResponse<void>> enqueueDelete(
    int contactId, {
    required DateTime now,
  }) async {
    try {
      final existing = _tryDecode(_box.get(_key(contactId)));
      if (existing?.type == SyncOperationType.deleteContact) {
        return SuccessResponse<void>(data: null);
      }
      final operation = SyncOperation(
        contactId: contactId,
        type: SyncOperationType.deleteContact,
        createdAt: now,
      );
      await _box.put(_key(contactId), operation.toJsonString());
      return SuccessResponse<void>(data: null);
    } catch (e) {
      return _error<void>('Failed to queue the deletion: $e');
    }
  }

  @override
  Future<BaseResponse<List<SyncOperation>>> getOperations() async {
    try {
      return SuccessResponse<List<SyncOperation>>(data: _readAll());
    } catch (e) {
      return _error<List<SyncOperation>>('Failed to read the sync queue: $e');
    }
  }

  @override
  Future<BaseResponse<void>> saveOperation(SyncOperation operation) async {
    try {
      await _box.put(_key(operation.contactId), operation.toJsonString());
      return SuccessResponse<void>(data: null);
    } catch (e) {
      return _error<void>('Failed to update the sync queue: $e');
    }
  }

  @override
  Future<BaseResponse<void>> removeOperation(int contactId) async {
    try {
      await _box.delete(_key(contactId));
      return SuccessResponse<void>(data: null);
    } catch (e) {
      return _error<void>('Failed to update the sync queue: $e');
    }
  }

  @override
  Future<BaseResponse<void>> resetFailedOperations() async {
    try {
      final reset = <String, String>{};
      for (final operation in _readAll()) {
        if (operation.status != SyncOperationStatus.failed) continue;
        reset[_key(operation.contactId)] = operation
            .copyWith(
              status: SyncOperationStatus.pending,
              attempts: 0,
              clearNextAttempt: true,
              clearLastError: true,
            )
            .toJsonString();
      }
      await _box.putAll(reset);
      return SuccessResponse<void>(data: null);
    } catch (e) {
      return _error<void>('Failed to update the sync queue: $e');
    }
  }

    @override
  Stream<List<SyncOperation>> watchOperations() {
    // An explicit controller instead of `async*`: cancelling the listener
    // must release the Hive watcher straight away (an `async*` generator
    // suspended on `box.watch()` can keep the box from closing).
    late final StreamController<List<SyncOperation>> controller;
    StreamSubscription<BoxEvent>? boxSubscription;
    controller = StreamController<List<SyncOperation>>(
      onListen: () {
        controller.add(_readAll());
        boxSubscription = _box.watch().listen(
          (_) => controller.add(_readAll()),
        );
      },
      onCancel: () {
        boxSubscription?.cancel();
        boxSubscription = null;
      },
    );
    return controller.stream;
  }

  List<SyncOperation> _readAll() {
    final operations = <SyncOperation>[];
    for (final raw in _box.values) {
      final operation = _tryDecode(raw);
      if (operation != null) operations.add(operation);
    }
    operations.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      return byTime != 0 ? byTime : a.contactId.compareTo(b.contactId);
    });
    return operations;
  }

  SyncOperation? _tryDecode(String? raw) {
    if (raw == null) return null;
    try {
      return SyncOperation.fromJsonString(raw);
    } catch (_) {
      return null;
    }
  }

  ErrorResponse<T> _error<T>(String message) {
    return ErrorResponse<T>(error: LocalException(message: message));
  }
}
