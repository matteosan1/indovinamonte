import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'models.dart';
import 'preferences.dart';
import 'notification_bell.dart';
import 'help_dialogue.dart';

class ClassificaScreen extends StatefulWidget {
  final RispostaClassificaModel? rispostaModel;
  const ClassificaScreen({super.key, this.rispostaModel});
  
  @override
  State<ClassificaScreen> createState() => _ClassificaScreenState();
}

class _ClassificaScreenState extends State<ClassificaScreen> {
  DateTime? _ultimoControlloAttivita;
  bool _isLoadingPrefs = true;

  @override
  void initState() {
    super.initState();
    _caricaUltimoControllo();
  }

  Future<void> _caricaUltimoControllo() async {
    final data = await PreferencesService.get<DateTime>(PrefKeys.ultimoControlloAttivita);
    setState(() {
      _ultimoControlloAttivita = data;
      _isLoadingPrefs = false;
    });
  }

  Future<void> _aggiornaUltimoControllo() async {
    final oraAttuale = DateTime.now();
    setState(() {
      _ultimoControlloAttivita = oraAttuale;
    });
    await PreferencesService.set<DateTime>(PrefKeys.ultimoControlloAttivita, oraAttuale);

  }

  Future<RispostaClassificaModel> _scaricaClassifica() async {
    final response = await http.get(Uri.parse('${ApiConstants.scriptUrl}?action=classifica'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return RispostaClassificaModel.fromJson(json);
    } else {
      throw Exception('Errore di risposta dal server: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Classifica', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          if (!_isLoadingPrefs)
            NotificationBellWidget(
              aggiornamenti: widget.rispostaModel?.ultimiAggiornamenti ?? [],
              ultimoControlloUtente: _ultimoControlloAttivita,
              onBachecaAperta: _aggiornaUltimoControllo,
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
            tooltip: 'Aggiorna',
            onPressed: () => setState(() {}),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Color(0xFF00E5FF)),
            tooltip: 'Guida Punteggi',
            onPressed: () {
              HelpDialog.mostra(
                context,
                titolo: 'Guida Classifica e Statistiche',
                sezioni: [
                  HelpSection(
                    icona: Icons.hourglass_top,
                    titolo: 'Attesa Monte Ufficiali',
                    descrizione: 'Prima dell\'uscita delle monte ufficiali i punteggi non sono visibili. Puoi comunque consultare le statistiche generali.',
                  ),
                  HelpSection(
                    icona: Icons.verified_user,
                    titolo: 'Calcolo Punteggio',
                    descrizione: 'A monte pubblicate, ogni accoppiata Contrada-Fantino indovinata (anche parziale) assegna punti alla tua schedina.',
                  ),
                  HelpSection(
                    icona: Icons.emoji_events,
                    titolo: 'Premi Speciali',
                    descrizione: '• L\'Infallibile: assegnato a chi indovina il più accoppiate.\n• Il Visionario: assegnato a chi indovina le accoppiate più rare o complesse.',
                  ),
                  HelpSection(
                    icona: Icons.expand_more,
                    titolo: 'Dettaglio Giocatori',
                    descrizione: 'Tocca un utente in classifica per espandere la sua riga e consultare le singole scelte inviate.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: _isLoadingPrefs
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF003366)))
        : FutureBuilder<RispostaClassificaModel>(
          future: _scaricaClassifica(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF003366)));
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
                      const SizedBox(height: 12),
                      Text(
                        'Errore nel caricamento:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => setState(() {}),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Riprova'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003366),
                          foregroundColor: Colors.white,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }
            final dati = snapshot.data!;

            return RefreshIndicator(
              color: const Color(0xFF003366),
              onRefresh: () async => setState(() {}),
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildStatusBanner(dati.montePubblicate),
                  const SizedBox(height: 16),

                  if (dati.montePubblicate && (dati.infallibile != null || dati.visionario != null)) ...[
                    _buildSectionHeader('🏆 Premi Speciali'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (dati.infallibile != null)
                          Expanded(
                            child: _buildPremioCard(
                              title: 'L\'Infallibile',
                              premio: dati.infallibile!,
                              icon: Icons.workspace_premium,
                              accentColor: const Color(0xFFFFD700),
                            ),
                          ),
                        if (dati.infallibile != null && dati.visionario != null)
                          const SizedBox(width: 12),
                          if (dati.visionario != null)
                            Expanded(
                              child: _buildPremioCard(
                                title: 'Il Visionario',
                                premio: dati.visionario!,
                                icon: Icons.remove_red_eye,
                                accentColor: const Color(0xFF00E5FF),
                              ),
                            ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  _buildSectionHeader('Statistiche'),
                  const SizedBox(height: 8),
                  _buildStatisticheCard(dati.statistiche),
                  const SizedBox(height: 20),
                  _buildSectionHeader('Classifica Generale (${dati.classifica.length})'),
                  const SizedBox(height: 8),

                  if (!dati.montePubblicate) ...[
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.lock_clock_outlined, size:40, color: Colors.amber),
                              SizedBox(height: 12),
                              Text(
                                'Classifica non ancora disponibile.',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ]
                          )
                        )
                      )
                    )
                  ] else if (dati.classifica.isEmpty) ...[
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            'Nessun pronostico inviato finora.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      ),
                    )
                  ] else ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: dati.classifica.length,
                      itemBuilder: (context, index) {
                        final utente = dati.classifica[index];
                        final pos = index + 1;
                        return _buildUtenteTile(utente, pos, dati.montePubblicate);
                      },
                    ),
                  ],
              ),
            );
          },
        ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF003366),
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildStatusBanner(bool montePubblicate) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: montePubblicate ? const Color(0xFFE0F2FE) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: montePubblicate ? const Color(0xFF0288D1) : const Color(0xFFF59E0B),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            montePubblicate ? Icons.verified : Icons.hourglass_top,
            color: montePubblicate ? const Color(0xFF0288D1) : const Color(0xFFD97706),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              montePubblicate
                  ? 'Monte ufficiali pubblicate! Punteggi calcolati.'
                  : 'Monte ufficiali non ancora inserite. I punteggi saranno visibili a monte confermate.',
              style: TextStyle(
                color: montePubblicate ? const Color(0xFF0369A1) : const Color(0xFFB45309),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremioCard({
    required String title,
    required PremioSpecial premio,
    required IconData icon,
    required Color accentColor,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accentColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              premio.nickname.isNotEmpty ? premio.nickname : 'Anonimo',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${premio.punteggio.toStringAsFixed(1)} pt',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticheCard(StatisticheGruppo stats) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            _buildStatRow(Icons.groups, 'Giocatori totali', '${stats.totaleGiocatori}'),
            if (stats.accoppiataPiuScelta != null) ...[
              const Divider(height: 16),
              _buildStatRow(
                Icons.handshake,
                'Accoppiata più gettonata',
                '${stats.accoppiataPiuScelta} (${stats.accoppiataConteggio} scelte)',
              ),
            ],
            if (stats.fantinoPiuScelto != null) ...[
              const Divider(height: 16),
              _buildStatRow(
                Icons.sports_score,
                'Fantino più scelto',
                '${stats.fantinoPiuScelto} (${stats.fantinoConteggio} volte)',
              ),
            ],
            if (stats.contradaPiuIncerta != null) ...[
              const Divider(height: 16),
              _buildStatRow(
                Icons.help_outline,
                'Contrada più incerta',
                '${stats.contradaPiuIncerta} (${stats.contradaNomiDiversi} nomi proposti)',
              ),
            ],
            const Divider(height: 16),
            _buildStatRow(
              Icons.star_outline,
              'Media esordienti ipotizzati',
              '${stats.percentualeMediaEsordienti.toStringAsFixed(1)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF00838F)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
        ),
      ],
    );
  }

  Widget _buildUtenteTile(UtenteClassifica utente, int pos, bool montePubblicate) {
    Color avatarBgColor;
    Color avatarTextColor = Colors.white;

    if (pos == 1) {
      avatarBgColor = const Color(0xFFFFD700);
      avatarTextColor = Colors.black87;
    } else if (pos == 2) {
      avatarBgColor = const Color(0xFFC0C0C0);
      avatarTextColor = Colors.black87;
    } else if (pos == 3) {
      avatarBgColor = const Color(0xFFCD7F32);
      avatarTextColor = Colors.white;
    } else {
      avatarBgColor = const Color(0xFFE0F2FE);
      avatarTextColor = const Color(0xFF0288D1);
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      elevation: pos <= 3 ? 2 : 0.8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: pos <= 3 ? BorderSide(color: avatarBgColor.withOpacity(0.8), width: 1.5) : BorderSide.none,
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: CircleAvatar(
          backgroundColor: avatarBgColor,
          foregroundColor: avatarTextColor,
          child: Text(
            '$pos',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          utente.nickname.isNotEmpty ? utente.nickname : 'Anonimo',
          style: TextStyle(
            fontWeight: pos <= 3 ? FontWeight.bold : FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF00ACC1)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            montePubblicate ? '${utente.punteggio.toStringAsFixed(1)} pt' : '---',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        children: [
          if (utente.choices.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const Text(
                    'Pronostico inviato:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: utente.choices.entries.map((e) {
                      return Chip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: const Color(0xFFF1F5F9),
                        label: Text(
                          '${e.key}: ${e.value}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF003366)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}