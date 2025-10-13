import 'package:flutter/material.dart';

class DebitNote extends StatefulWidget {
  const DebitNote({super.key});

  @override
  State<DebitNote> createState() => _DebitNoteState();
}

class _DebitNoteState extends State<DebitNote> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Debit note'), centerTitle: true),
      body: const Placeholder(),
    );
  }
}
