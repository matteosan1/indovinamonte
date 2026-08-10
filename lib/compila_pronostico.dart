import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'constants.dart';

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

  // --- FUNZIONE DI CONDIVISIONE ---
  void _condividiPronostico() {
    final nickname = _nicknameController.text.trim();
    final nicknameFinale = nickname.isNotEmpty ? nickname : 'Anonimo';

    if (_selezioni.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleziona almeno una montata prima di condividere!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('🐎 *FantaMonte Palio* 🐎');
    buffer.writeln('Ecco le mie montate per $nicknameFinale:\n');

    _selezioni.forEach((contrada, fantino) {
      buffer.writeln('• *$contrada*: $fantino');
    });

    buffer.writeln('\n_Tu chi vedi sulle monte? Invia anche il tuo pronostico!_');

    Share.share(
      buffer.toString(),
      subject: 'Il mio pronostico FantaMonte',
    );
  }

  Future<void> _inizializzaPagina() async {
    await _caricaNicknameSalvato();
    await _caricaDatiIniziali();
  }

  Future<void> _caricaNicknameSalvato() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNickname = prefs.getString('user_nickname');
      if (savedNickname != null && savedNickname.isNotEmpty) {
        setState(() {
          _nicknameController.text = savedNickname;
        });
      }
    } catch (e) {
      debugPrint('Errore nel caricamento del nickname locale: $e');
    }
  }

  Future<void> _salvaNicknameLocale(String nickname) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_nickname', nickname);
    } catch (e) {
      debugPrint('Errore nel salvataggio del nickname locale: $e');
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

  Future<void> _caricaDatiIniziali() async {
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

    if (_selezioni.length < _contrade.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Compila la scelta per tutte le ${_contrade.length} Contrade!'),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    final nicknameInserito = _nicknameController.text.trim();
    await _salvaNicknameLocale(nicknameInserito);

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.scriptUrl),
        headers: {'Content-Type': 'text/plain;charset=utf-8'},
        body: jsonEncode({
          'nickname': nicknameInserito,
          'choices': _selezioni,
        }),
      );

      if (response.statusCode == 302 || response.statusCode == 301) {
        String? redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          await http.get(Uri.parse(redirectUrl));
        }
      }

      if (!mounted) return;

      // Dialog di conferma con opzione diretta di condivisione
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
          content: Text('Buona fortuna $nicknameInserito! La tua schedina è stata registrata.'),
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
            onPressed: _isLoading ? null : _caricaDatiIniziali,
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
                  onRefresh: _caricaDatiIniziali,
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
                                labelText: 'Il tuo Nickname / Nome',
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

                        // LISTA DELLE CONTRADE CON STEMMA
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

                        // Pulsante Invia Pronostico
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