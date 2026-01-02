import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'receipt.dart';

class BookingStatusScreen extends StatelessWidget {
  final String bookingId;
  const BookingStatusScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection("bookings").doc(bookingId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        if (data == null) return const Scaffold(body: Center(child: Text("Booking not found")));

        if (data["status"] == "paid") {
          return ReceiptScreen(bookingId: bookingId);
        }

        return const Scaffold(body: Center(child: Text("Waiting for payment...")));
      },
    );
  }
}
