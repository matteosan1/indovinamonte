class StatisticheGruppo {
    final int totaleGiocatori;
    final String? accoppiataPiuScelta;
    final int accoppiataConteggio;
    final String? fantinoPiuScelto;
    final int fantinoConteggio;
    final String? contradaPiuIncerta;
    final int contradaNomiDiversi;
    final double percentualeMediaEsordienti;
 
    StatisticheGruppo({
        required this.totaleGiocatori,
        this.accoppiataPiuScelta,
        this.accoppiataConteggio = 0,
        this.fantinoPiuScelto,
        this.fantinoConteggio = 0,
        this.contradaPiuIncerta,
        this.contradaNomiDiversi = 0,
        required this.percentualeMediaEsordienti,
    });

    factory StatisticheGruppo.fromJson(Map<String, dynamic> json) {
        final accoppiata = json['accoppiataPiuScelta'];
        final fantino = json['fantinoPiuScelto'];
        final contrada = json['contradaPiuIncerta'];

        return StatisticheGruppo(
            totaleGiocatori: json['totaleGiocatori'] ?? 0,
            accoppiataPiuScelta: accoppiata != null ? accoppiata['nome'] : null,
            accoppiataConteggio: accoppiata != null ? accoppiata['conteggio'] ?? 0 : 0,
            fantinoPiuScelto: fantino != null ? fantino['nome'] : null,
            fantinoConteggio: fantino != null ? fantino['conteggio'] ?? 0 : 0,
            contradaPiuIncerta: contrada != null ? contrada['contrada'] : null,
            contradaNomiDiversi: contrada != null ? contrada['numeroNomiDiversi'] ?? 0 : 0,
            percentualeMediaEsordienti: (json['percentualeMediaEsordienti'] as num?)?.toDouble() ?? 0.0,
        );
    }
}

class PremioSpecial {
  final String nickname;
  final double punteggio;

  PremioSpecial({required this.nickname, required this.punteggio});

  factory PremioSpecial.fromJson(Map<String, dynamic> json) {
    return PremioSpecial(
      nickname: json['nickname'] ?? '',
      punteggio: (json['punteggio'] as num).toDouble(),
    );
  }
}

class UtenteClassifica {
  final String nickname;
  final double punteggio;
  final String? dataInvio;
  final Map<String, String> choices; // Mappa "Contrada": "Fantino"

  UtenteClassifica({
    required this.nickname,
    required this.punteggio,
    this.dataInvio,
    required this.choices,
  });

  factory UtenteClassifica.fromJson(Map<String, dynamic> json) {
    // Decodifica della mappa delle scelte (choices)
    final rawChoices = json['choices'] as Map<String, dynamic>? ?? {};
    final parsedChoices = rawChoices.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    return UtenteClassifica(
      nickname: json['nickname'] ?? '',
      punteggio: (json['punteggio'] as num?)?.toDouble() ?? 0.0,
      dataInvio: json['dataInvio']?.toString(),
      choices: parsedChoices,
    );
  }
}

class AggiornamentoAttivita {
    final String nickname;
    final DateTime timestamp;

    AggiornamentoAttivita({
        required this.nickname,
        required this.timestamp,
    });

    factory AggiornamentoAttivita.fromJson(Map<String, dynamic> json) {
        return AggiornamentoAttivita(
            nickname: json['nickname'] ?? '',
            timestamp: DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now(),
        );
    }
}

class RispostaClassificaModel {
  final bool montePubblicate;
  final PremioSpecial? infallibile;
  final PremioSpecial? visionario;
  final StatisticheGruppo statistiche;
  final List<AggiornamentoAttivita> ultimiAggiornamenti;
  final List<UtenteClassifica> classifica;

  RispostaClassificaModel({
    required this.montePubblicate,
    this.infallibile,
    this.visionario,
    required this.statistiche,
    required this.ultimiAggiornamenti,
    required this.classifica,
  });

  factory RispostaClassificaModel.fromJson(Map<String, dynamic> json) {
    return RispostaClassificaModel(
      montePubblicate: json['montePubblicate'] ?? false,
      infallibile: json['infallibile'] != null
        ? PremioSpecial.fromJson(json['infallibile'])
        : null,
      visionario: json['visionario'] != null
        ? PremioSpecial.fromJson(json['visionario'])
        : null,
      statistiche: StatisticheGruppo.fromJson(json['statistiche'] ?? {}),
      ultimiAggiornamenti: (json['ultimiAggiornamenti'] as List? ?? [])
        .map((item) => AggiornamentoAttivita.fromJson(item))
        .toList(),
      classifica: (json['classifica'] as List? ?? [])
          .map((item) => UtenteClassifica.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

// final response = await http.get(Uri.parse(ApiConstants.scriptUrl));

// if (response.statusCode == 200) {
//     final Map<String, dynamic> data = jsonDecode(response.body);
//     final risposta = RispostaClassificaModel.fromJson(data);

//     print(risposta.statistiche.fantinoPiuScelto);
//     print(risposta.classifica.first.nickname);
// }