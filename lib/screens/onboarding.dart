import 'package:flutter/material.dart';


class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: [
          _buildPage("Find Your Dream Apartment", "Search by location and book easily."),
          _buildPage("Secure Payments", "Pay with Airtel Money, Mpamba, or Bank securely."),
          _buildPage("Manage Bookings", "Track your reservations in one place."),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_forward),
        onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    );
  }

  Widget _buildPage(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.house, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            Text(title, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(subtitle, style: TextStyle(fontSize: 18), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
