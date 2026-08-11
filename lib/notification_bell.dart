import 'package:flutter/material.dart';
import 'models.dart';

class NotificationBellWidget extends StatefulWidget {
  final List<AggiornamentoAttivita> aggiornamenti;
  final DateTime? ultimoControlloUtente;
  final VoidCallback onBachecaAperta;

  const NotificationBellWidget({
    super.key,
    required this.aggiornamenti,
    this.ultimoControlloUtente,
    required this.onBachecaAperta,
  });

  @override
  State<NotificationBellWidget> createState() => _NotificationBellWidgetState();
}

class _NotificationBellWidgetState extends State<NotificationBellWidget> {
  @override
  Widget build(BuildContext context) {    
    final nonLetti = widget.aggiornamenti.where((a) {
      if (widget.ultimoControlloUtente == null) return true;
      return a.timestamp.isAfter(widget.ultimoControlloUtente!);
    }).length;

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            widget.onBachecaAperta();
            _mostraBachecaAttivita(context);
          },
        ),
        if (nonLetti > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Text(
                '$nonLetti',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  void _mostraBachecaAttivita(BuildContext context) {
    showModalBottomSheet(
      context: context,
shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
),
builder: (ctx) {
return Padding(
    padding: const EdgeInsets.all(16.0),
    child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attività Recenti 🔔',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                )
              ],
            ),
            const Divider(),
            if (widget.aggiornamenti.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('Nessun aggiornamento recente.')),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.aggiornamenti.length,
                  itemBuilder: (context, index) {
                    final item = widget.aggiornamenti[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo.shade100,
                        child: Icon(Icons.edit_note, color: Colors.indigo.shade800),
                      ),
                      title: Text(
                        '${item.nickname} ha inviato un pronostico',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        _formattaOra(item.timestamp),
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  },
                ),
              ),  
            ],
          ),
        );
      },
    );
  }

  String _formattaOra(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Proprio ora';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min fa';
    if (diff.inHours < 24) return '${diff.inHours} ore fa';
    return '${dt.day}/${dt.month} alle ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
