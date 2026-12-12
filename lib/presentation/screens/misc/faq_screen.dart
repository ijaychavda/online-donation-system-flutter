import 'package:flutter/material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ExpansionTile(
            title: Text('How are campaigns verified?'),
            children: [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text('We verify documents, organizers, and beneficiaries before listing.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('When will I get a receipt?'),
            children: [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text('Receipts are issued instantly after successful payment.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
