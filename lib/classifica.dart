import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ClassificaScreen extends StatefulWidget {
    const ClassificaScreen({super.key});

    @override
    State<ClassificaScreen> createState() => _ClassificaScreenState();
}

class _ClassificaScreenState extends State<ClassificaScreen> {
    Future<Map<String, dynamic>> _scaricaClassifica() async {
        final response = await http.get(Uri.parse('${ApiConstants.scriptUrl}?action=classifica'));
        if (response.statusCode == 200) {
            return jsonDecode(response.body);
        } else {
            throw Exception('Errore di risposta dal server: ${response.statusCode}');
        }
    }

    @override
    Widget build(BuildContext context) {
        // return Scaffold(
        //     appBar: AppBar(
        //         title: const Text('Classifica in Tempo Reale'),
        //     ),
        //     body: FutureBuilder<Map<String, dynamic>>(
        //         future: _scaricaClassifica(),
        //         builder: (context, snapshot) {
        //         if (snapshot.connectionState == ConnectionState.waiting) {
        //             return const Center(child: CircularProgressIndicator());
        //         }

        //         if (snapshot.hasError) {
        //             return Center(
        //                 child: Column(
        //                     mainAxisAlignment: MainAxisAlignment.center,
        //                     children: [
        //                         const Icon(Icons.error_outline, size: 48, color: Colors.red),
        //                         const SizedBox(height: 12),
        //                         Text('Errore nel caricamento: ${snapshot.error}'),
        //                         ElevatedButton(
        //                             onPressed: () => setState(() {}),
        //                             child: const Text('Aggiorna'),
        //                         )
        //                     ],
        //                 ),
        //             );
        //         }

        //         final data = snapshot.data!;
        //         final bool montePubblicate = data['montePubblicate'] ?? false;
        //         final List classifica = data['classifica'] ?? [];

        //         return RefreshIndicator(
        //             onRefresh: () async {
        //                 setState(() {});
        //             },
        //             child: ListView(
        //                 padding: const EdgeInsets.all(16.0),
        //                 children: [
        //                     Container(
        //                         padding: const EdgeInsets.all(12),
        //                         decoration: BoxDecoration(
        //                             color: montePubblicate ? Colors.green.shade100 : Colors.amber.shade100,
        //                             borderRadius: BorderRadius.circular(8),
        //                             border: Border.all(
        //                                 color: montePubblicate ? Colors.green.shade700 : Colors.amber.shade800,
        //                             ),
        //                         ),
        //                         child: Row(
        //                             children: [
        //                                 Icon(
        //                                     montePubblicate ? Icons.verified : Icons.hourglass_top,
        //                                     color: montePubblicate ? Colors.green.shade800 : Colors.amber.shade900,
        //                                 ),
        //                                 const SizedBox(width: 10),
        //                                 Expanded(
        //                                     child: Text(
        //                                         montePubblicate
        //                                         ? 'Monte ufficiali pubblicate! Punteggi calcolati.'
        //                                         : 'Monte ufficiali non ancora inserite dal Master. I punteggi saranno visibili a monte confermate.',
        //                                         style: TextStyle(
        //                                             color: montePubblicate ? Colors.green.shade900 : Colors.amber.shade900,
        //                                             fontWeight: FontWeight.w600,
        //                                         ),
        //                                     ),
        //                                 ),
        //                             ],
        //                         ),
        //                     ),
        //                     const SizedBox(height: 16),
        //                     if (classifica.isEmpty)
        //                         const Padding(
        //                             padding: EdgeInsets.all(32.0),
        //                             child: Center(child: Text('Nessun pronostico inviato finora.')),
        //                         )
        //                     else
        //                         ListView.builder(
        //                             shrinkWrap: true,
        //                             physics: const NeverScrollableScrollPhysics(),
        //                             itemCount: classifica.length,
        //                             itemBuilder: (context, index) {
        //                                 final item = classifica[index];
        //                                 final pos = index + 1;
        //                                 final nickname = item['nickname'] ?? 'Anonimo';
        //                                 final punteggio = item['punteggio'] ?? 0;

        //                                 return Card(
        //                                     margin: const EdgeInsets.symmetric(vertical: 4.0),
        //                                     elevation: pos <= 3 ? 3 : 1,
        //                                     child: ListTile(
        //                                         leading: CircleAvatar(
        //                                             backgroundColor: pos == 1
        //                                             ? const Color(0xFFFFD700) // Oro
        //                                             : pos == 2
        //                                             ? const Color(0xFFC0C0C0) // Argento
        //                                             : pos == 3
        //                                             ? const Color(0xFFCD7F32) // Bronzo
        //                                             : Colors.grey.shade300,
        //                                             foregroundColor: pos <= 3 ? Colors.black : Colors.black87,
        //                                             child: Text(
        //                                                 '$pos',
        //                                                 style: const TextStyle(fontWeight: FontWeight.bold),
        //                                             ),
        //                                         ),
        //                                         title: Text(
        //                                             nickname,
        //                                             style: const TextStyle(fontWeight: FontWeight.bold),
        //                                         ),
        //                                         trailing: Container(
        //                                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        //                                             decoration: BoxDecoration(
        //                                                 color: const Color(0xFF8B0000),
        //                                                 borderRadius: BorderRadius.circular(12),
        //                                             ),
        //                                             child: Text(
        //                                                 '$punteggio pt',
        //                                                 style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        //                                             ),
        //                                         ),
        //                                     ),
        //                                 );
        //                             },
        //                         ),
        //                     ],
        //                 ),
        //             );
        //         },
        //     ),
        // );
        return Scaffold(
  appBar: AppBar(
    title: const Text('Classifica in Tempo Reale'),
    // Aggiunto pulsante di aggiornamento manuale nell'AppBar
    actions: [
      IconButton(
        icon: const Icon(Icons.refresh),
        tooltip: 'Aggiorna',
        onPressed: () => setState(() {}),
      ),
    ],
  ),
  body: FutureBuilder<Map<String, dynamic>>(
    future: _scaricaClassifica(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                'Errore nel caricamento: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.refresh),
                label: const Text('Riprova'),
              )
            ],
          ),
        );
      }

      final data = snapshot.data!;
      final bool montePubblicate = data['montePubblicate'] ?? false;
      final List classifica = data['classifica'] ?? [];

      return RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Banner stato monte ufficiali (Stile integrato nel tema blu)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: montePubblicate 
                    ? const Color(0xFFE0F2FE) // Azzurro chiaro soft
                    : const Color(0xFFFFF7ED), // Arancio/Amber soft per l'attesa
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: montePubblicate 
                      ? const Color(0xFF0288D1) 
                      : const Color(0xFFF59E0B),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    montePubblicate ? Icons.verified : Icons.hourglass_top,
                    color: montePubblicate 
                        ? const Color(0xFF0288D1) 
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      montePubblicate
                          ? 'Monte ufficiali pubblicate! Punteggi calcolati.'
                          : 'Monte ufficiali non ancora inserite. I punteggi saranno visibili a monte confermate.',
                      style: TextStyle(
                        color: montePubblicate 
                            ? const Color(0xFF0369A1) 
                            : const Color(0xFFB45309),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (classifica.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: Text(
                    'Nessun pronostico inviato finora.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: classifica.length,
                itemBuilder: (context, index) {
                  final item = classifica[index];
                  final pos = index + 1;
                  final nickname = item['nickname'] ?? 'Anonimo';
                  final punteggio = item['punteggio'] ?? 0;

                  // Definizione colori podio e badge
                  Color avatarBgColor;
                  Color avatarTextColor = Colors.white;

                  if (pos == 1) {
                    avatarBgColor = const Color(0xFFFFD700); // Oro
                    avatarTextColor = Colors.black87;
                  } else if (pos == 2) {
                    avatarBgColor = const Color(0xFFC0C0C0); // Argento
                    avatarTextColor = Colors.black87;
                  } else if (pos == 3) {
                    avatarBgColor = const Color(0xFFCD7F32); // Bronzo
                    avatarTextColor = Colors.white;
                  } else {
                    avatarBgColor = const Color(0xFFE0F2FE); // Azzurrino per gli altri
                    avatarTextColor = const Color(0xFF0288D1);
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4.0),
                    elevation: pos <= 3 ? 2 : 0.8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: pos <= 3 
                          ? BorderSide(color: avatarBgColor.withOpacity(0.6), width: 1.5)
                          : BorderSide.none,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: avatarBgColor,
                        foregroundColor: avatarTextColor,
                        child: Text(
                          '$pos',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        nickname,
                        style: TextStyle(
                          fontWeight: pos <= 3 ? FontWeight.bold : FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          // Gradiente Blu Oceano -> Ciano per i badge dei punteggi
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1565C0), // Blu oceano
                              Color(0xFF00ACC1), // Ciano
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$punteggio pt',
                          style: const TextStyle(
                            color: Colors.white, 
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      );
    },
  ),
);
    }
}