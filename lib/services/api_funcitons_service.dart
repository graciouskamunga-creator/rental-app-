import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ApiFunctionsService {
  final String functionsBase = 'https://us-central1-YOUR-PROJECT.cloudfunctions.net'; // replace

  Future<Map<String, dynamic>> createBookingAndStartPayment({
    required String apartmentId,
    required String name,
    required String phone,
    required String paymentMethod,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final idToken = await user.getIdToken();
    final url = Uri.parse('$functionsBase/createBookingAndInitPayment');

    final res = await http.post(url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken'
      },
      body: jsonEncode({
        'apartmentId': apartmentId,
        'name': name,
        'phone': phone,
        'paymentMethod': paymentMethod
      })
    );

    if (res.statusCode != 200) throw Exception('Booking failed: ${res.body}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
