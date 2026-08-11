import 'package:flutter/material.dart';

class HelpDialog extends StatelessWidget {
  final String titolo;
  final List<HelpSection> sezioni;

  const HelpDialog({
    super.key,
    required this.titolo,
    required this.sezioni,
  });

  static void mostra(BuildContext context, {required String titolo, required List<HelpSection> sezioni}) {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(titolo: titolo, sezioni: sezioni),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.help_outline, color: Color(0xFF003366)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titolo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Corretto: applicato al parametro mainAxisSize
          children: sezioni.map((s) => _buildSezione(s)).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ho capito', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF003366))),
        ),
      ],
    );
  }

  Widget _buildSezione(HelpSection sezione) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(sezione.icona, size: 18, color: const Color(0xFF00838F)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sezione.titolo,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            sezione.descrizione,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class HelpSection {
  final IconData icona;
  final String titolo;
  final String descrizione;

  const HelpSection({
    required this.icona,
    required this.titolo,
    required this.descrizione,
  });
}