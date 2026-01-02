import 'package:cloud_firestore/cloud_firestore.dart';
//import '../services/firestore_service.dart';
//import 'package:rental_app/firebase_options.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> apartmentsStream() {
    return _db.collection('apartments').snapshots().map((snap) =>
        snap.docs.map((d) { final m = d.data(); m['_id'] = d.id; return m; }).toList());
  }

  Future<Map<String, dynamic>> getApartment(String id) async {
    final doc = await _db.collection('apartments').doc(id).get();
    final data = doc.data()!;
    data['_id'] = doc.id;
    return data;
  }

  Future<List<Map<String, dynamic>>> getMyBookings(String uid) async {
    final snap = await _db.collection('bookings').where('userId', isEqualTo: uid).orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) { final m=d.data(); m['_id']=d.id; return m; }).toList();
  }

  Future<Map<String, dynamic>> getBooking(String id) async {
    final doc = await _db.collection('bookings').doc(id).get();
    final m = doc.data()!;
    m['_id'] = doc.id;
    return m;
  }
}
