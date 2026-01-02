import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_webview.dart';

class BookingScreen extends StatefulWidget {
  final String apartmentId;
  const BookingScreen({super.key, required this.apartmentId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  bool _loading = false;

  Future<void> _book() async {
    if (_nameCtl.text.isEmpty || _phoneCtl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fill all fields")));
      return;
    }

    setState(() => _loading = true);

    final bookingRef = await FirebaseFirestore.instance.collection("bookings").add({
      "apartmentId": widget.apartmentId,
      "name": _nameCtl.text,
      "phone": _phoneCtl.text,
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
    });

    setState(() => _loading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(bookingId: bookingRef.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking"), backgroundColor: Colors.blueAccent),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: "Full Name")),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: "Phone")),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.all(14)),
              onPressed: _loading ? null : _book,
              child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text("Proceed to Payment"),
            ),
          )
        ]),
      ),
    );
  }
}
