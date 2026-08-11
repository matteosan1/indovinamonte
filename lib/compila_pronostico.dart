import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'preferences.dart';
import 'models.dart';
import 'constants.dart';
import 'help_dialogue.dart';

class CompilaPronosticoScreen extends StatefulWidget {
  const CompilaPronosticoScreen({super.key});

  @override
  State<CompilaPronosticoScreen> createState() => _CompilaPronosticoScreenState();
}

class _CompilaPronosticoScreenState extends State<CompilaPronosticoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nicknameController = TextEditingController();

  List<String> _contrade = [];
  List<String> _fantini = [];
  final Map<String, String> _selezioni = {};

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _inizializzaPagina();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _condividiPronostico() {
    final nickname = _nicknameController.text.trim();
    final nicknameFinale = nickname.isNotEmpty ? nickname : 'Anonimo';

    if (_selezioni.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleziona almeno una monta prima di condividere !'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('🐎 *Indovina le monte* 🐎');
    buffer.writeln('Ecco le mie ($nicknameFinale):\n');

    _selezioni.forEach((contrada, fantino) {
      buffer.writeln('• *$contrada*: $fantino');
    });

    buffer.writeln('\n_Invia anche te il pronostico !_');
    final testoInviato = buffer.toString();
    
    Share.share(
      buffer.toString(),
      subject: 'Il mio pronostico IndovinaMonte',
    );
  }

  Future<void> _inizializzaPagina() async {
    await _caricaDatiLocali();
    await _caricaDatiInizialiServer();
  }

  Future<void> _caricaDatiLocali() async {
    try {
      final savedNickname = await PreferencesService.get<String>(PrefKeys.nickname);
      if (savedNickname != null && savedNickname.isNotEmpty) {
        _nicknameController.text = savedNickname;
      }

      final savedChoices = await PreferencesService.get<Map<String, String>>(PrefKeys.scelte);
      print ("$savedChoices");
      if (savedChoices != null) {
        setState(() {
        //   _selezioni = savedChoices.map((key, value) => MapEntry(key, value.toString()));
          _selezioni.clear();
          _selezioni.addAll(savedChoices.map((key, value) => MapEntry(key, value.toString())));
          print ("$_selezioni");
        });
      }
    } catch (e) {
      debugPrint('Errore nel caricamento dei dati locali: $e');
    }
  }

  Future<void> _salvaDatiLocali(String nickname) async {
    try {
      await PreferencesService.set<String>(PrefKeys.nickname, nickname);
      await PreferencesService.set<Map<String, String>>(PrefKeys.scelte, _selezioni);
    } catch (e) {
      debugPrint('Errore nel salvataggio dei dati locali: $e');
    }
  }

  Future<void> _salvaSelezioneSingola(String contrada, String fantino) async {
    try {
      await PreferencesService.set<Map<String, String>>(PrefKeys.scelte, _selezioni);
    } catch (e) {
      debugPrint('Errore nel salvataggio della selezione per $contrada: $e');
    }
  }

  Future<http.Response> _getWithRedirects(String urlStr) async {
    var client = http.Client();
    try {
      var response = await client.get(Uri.parse(urlStr));
      if (response.statusCode == 302 || response.statusCode == 301) {
        String? redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          return await client.get(Uri.parse(redirectUrl));
        }
      }
      return response;
    } finally {
      client.close();
    }
  }

  Future<void> _caricaDatiInizialiServer() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _getWithRedirects('${ApiConstants.scriptUrl}?action=init');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _contrade = List<String>.from(data['contrade'] ?? []);
            _fantini = List<String>.from(data['fantini'] ?? []);
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Errore nel caricamento dati.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Errore server (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Impossibile connettersi al server. ($e)';
        _isLoading = false;
      });
    }
  }

  Future<void> _inviaPronostico() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selezioni.length == 0) { // _contrade.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Compila almeno una scelta !'),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    final nicknameInserito = _nicknameController.text.trim();
    await _salvaDatiLocali(nicknameInserito);
    
    final pronosticoUtente = UtenteClassifica(
      nickname: nicknameInserito,
      punteggio: 0.0,
      dataInvio: DateTime.now().toIso8601String(),
      choices: _selezioni,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.scriptUrl),
        headers: {'Content-Type': 'text/plain;charset=utf-8'},
        body: jsonEncode({
          'nickname': pronosticoUtente.nickname,
          'choices': pronosticoUtente.choices,
        }),
      );

      if (response.statusCode == 302 || response.statusCode == 301) {
        String? redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          await http.get(Uri.parse(redirectUrl));
        }
      }

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Pronostico Inviato!'),
            ],
          ),
          content: Text('Buona fortuna $nicknameInserito! I tuoi pronostici sono stati registrati.'),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                _condividiPronostico();
              },
              icon: const Icon(Icons.share, size: 18),
              label: const Text('Condividi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Chiudi'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Errore di rete durante l\'invio.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: const Text(
          'Possibili Monte',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF003366),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF00E5FF)),
            tooltip: 'Condividi pronostico',
            onPressed: _condividiPronostico,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
            tooltip: 'Aggiorna dati',
            onPressed: _isLoading ? null : _caricaDatiInizialiServer,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Color(0xFF00E5FF)),
            tooltip: 'Come funziona',
            onPressed: () {
              HelpDialog.mostra(
                context,
                titolo: 'Guida Inserimento Pronostico',
                sezioni: [
                  HelpSection(
                    icona: Icons.touch_app,
                    titolo: 'Compilazione Pronostico',
                    descrizione: 'Seleziona per ogni Contrada il fantino che ritieni sarà scelto per la prima prova.',
                  ),
                  HelpSection(
                    icona: Icons.badge,
                    titolo: 'Soprannome',
                    descrizione: 'Inserisci il tuo nome o soprannome prima dell\'invio per comparire in classifica.',
                  ),
                  HelpSection(
                    icona: Icons.send,
                    titolo: 'Invio e Modifiche',
                    descrizione: 'Puoi inviare e modificare il tuo pronostico quante volte vuoi fino alla scadenza del termine ufficiale.',
                  ),
                  HelpSection(
                    icona: Icons.share,
                    titolo: 'Condivisione',
                    descrizione: 'Usa il tasto di condivisione per inviare il tuo pronostico agli amici.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF003366)))
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _inizializzaPagina,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF003366),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                          label: const Text('Riprova'),
                        )
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF003366),
                  onRefresh: _caricaDatiInizialiServer,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16.0),
                      children: [
                        // Card per il Nickname
                        Card(
                          elevation: 2,
                          color: Colors.white,
                          shadowColor: const Color(0xFF003366).withOpacity(0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: const Color(0xFF00E5FF).withOpacity(0.6), width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: TextFormField(
                              controller: _nicknameController,
                              style: const TextStyle(color: Color(0xFF003366)),
                              decoration: const InputDecoration(
                                labelText: 'Il tuo Nome',
                                labelStyle: TextStyle(color: Color(0xFF005580)),
                                prefixIcon: Icon(Icons.person, color: Color(0xFF00838F)),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFB0BEC5)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF00E5FF), width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.redAccent),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Inserisci un nome';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            'Associa un fantino a ogni Contrada:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF003366),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        ..._contrade.map((contrada) {
                          final String imageName = 'assets/contrade/${contrada.toLowerCase().replaceAll(' ', '')}.jpg';

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6.0),
                            color: Colors.white,
                            elevation: 1.5,
                            shadowColor: const Color(0xFF003366).withOpacity(0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: const Color(0xFF003366).withOpacity(0.1)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.asset(
                                      imageName,
                                      width: 36,
                                      height: 36,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.shield,
                                          color: Color(0xFF003366),
                                          size: 32,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      contrada,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF002244),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _selezioni[contrada],
                                      dropdownColor: Colors.white,
                                      style: const TextStyle(
                                        color: Color(0xFF003366),
                                        fontWeight: FontWeight.w600,
                                      ),
                                      hint: const Text('Seleziona...', style: TextStyle(color: Colors.black38)),
                                      isExpanded: true,
                                      iconEnabledColor: const Color(0xFF00838F),
                                      decoration: const InputDecoration(
                                        enabledBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(color: Color(0xFFCFD8DC)),
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(color: Color(0xFF00E5FF), width: 2),
                                        ),
                                      ),
                                      items: _fantini.map((fantino) {
                                        return DropdownMenuItem<String>(
                                          value: fantino,
                                          child: Text(
                                            fantino,
                                            style: const TextStyle(color: Color(0xFF003366)),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() {
                                            _selezioni[contrada] = val;
                                          });
                                          _salvaSelezioneSingola(contrada, val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                        const SizedBox(height: 28),
                        SizedBox(
                          height: 52,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF003366), Color(0xFF00838F)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF003366).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: _isSubmitting ? null : _inviaPronostico,
                              child: _isSubmitting
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text(
                                      'INVIA PRONOSTICO',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
    );
  }
}