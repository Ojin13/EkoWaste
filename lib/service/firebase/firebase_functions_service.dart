import 'package:cloud_functions/cloud_functions.dart';

const _endpointName = 'API';

class FirebaseFunctionsService {
  final _firebaseFunctions = FirebaseFunctions.instance;

  // Calls the Firebase function with the provided requestData and the serverAction, which will determine the action to
  // trigger in the Firebase function.This allows us to have only one Firebase function for all the actions we need.
  // Since we want to prevent cold starts we need to use minInstances: 1 to prevent function from stopping and therfore
  // having a single function for all actions saves quite a bit of money.
  //
  // Returns null in case of any backend error/exception/missing data for the action...
  // Returns the data from the Firebase function casted to provided generic type T in case of success.
  Future<T?> callFire<T>(
      {required String serverAction,
      required Map<String, dynamic> requestData,
      required T Function(dynamic) factory}) async {
    try {
      final rawData =
          await _firebaseFunctions.httpsCallable(_endpointName).call({
        'action': serverAction,
        'payload': requestData,
      });

      final serverResponse = FirebaseResponse.fromJson(rawData.data);

      if (serverResponse.error != null) {
        throw Exception(serverResponse.error);
      }

      return factory(serverResponse.data);
    } on FirebaseFunctionsException catch (firebaseInternalError) {
      print(firebaseInternalError.code);
      print(firebaseInternalError.details);
      print(firebaseInternalError.message);
      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }
}

// Generic class to handle the response from the Firebase function.
class FirebaseResponse {
  final dynamic data;
  final String? error;
  const FirebaseResponse({this.data, this.error});

  factory FirebaseResponse.fromJson(Map<dynamic, dynamic> json) {
    return FirebaseResponse(
      data: json['data'],
      error: json['error'],
    );
  }
}
