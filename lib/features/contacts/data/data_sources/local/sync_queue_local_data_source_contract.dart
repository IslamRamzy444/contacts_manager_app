import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';

abstract class SyncQueueLocalDataSourceContract {
  /// Queues the deletion of a contact. Asking twice (double tap) keeps the
  /// operation that is already queued, with its attempt count.
  Future<BaseResponse<void>> enqueueDelete(
    int contactId, {
    required DateTime now,
  });

  /// All queued operations, oldest first.
  Future<BaseResponse<List<SyncOperation>>> getOperations();

  Future<BaseResponse<void>> saveOperation(SyncOperation operation);

  Future<BaseResponse<void>> removeOperation(int contactId);

  /// Puts every failed operation back to pending with a fresh attempt count.
  Future<BaseResponse<void>> resetFailedOperations();

  /// The current queue, then again after every change to it.
  Stream<List<SyncOperation>> watchOperations();
}
