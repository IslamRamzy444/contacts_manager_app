import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:contacts_manager_app/core/network/connectivity_service.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: ConnectivityService)
class ConnectivityPlusService implements ConnectivityService {
  @override
  Stream<bool> get onlineChanges => Connectivity().onConnectivityChanged
      .map((results) => results.any((r) => r != ConnectivityResult.none))
      .distinct();
}
