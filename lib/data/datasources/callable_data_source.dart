import 'package:cloud_functions/cloud_functions.dart';

/// Narrow boundary over Firebase callable functions so repositories can be
/// unit-tested and screens never import the Cloud Functions SDK.
abstract interface class CallableDataSource {
  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> data);
}

class FirebaseCallableDataSource implements CallableDataSource {
  FirebaseCallableDataSource(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, dynamic> data,
  ) async {
    final callable = _functions.httpsCallable(name);
    final result = await callable.call<dynamic>(data);
    final raw = result.data;
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry<String, dynamic>(key.toString(), value),
      );
    }
    return <String, dynamic>{};
  }
}
