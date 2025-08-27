import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected => _checkConnectivity();

  @override
  Stream<bool> get onConnectivityChanged => 
      connectivity.onConnectivityChanged.map(_isConnected);

  Future<bool> _checkConnectivity() async {
    final result = await connectivity.checkConnectivity();
    return _isConnected(result);
  }

  bool _isConnected(ConnectivityResult result) {
    return result != ConnectivityResult.none;
  }
}
