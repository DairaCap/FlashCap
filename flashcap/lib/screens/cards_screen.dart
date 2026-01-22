
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flashcap/screens/study_screen.dart';
// Pantalla de Tarjetas
class CardsScreen extends StatefulWidget {
  final String deckId;
  final String deckName;
  const CardsScreen({super.key, required this.deckId, required this.deckName});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  void _addOrEditCard({DocumentSnapshot? card}) {
    final frontController = TextEditingController(text: card != null ? card['front'] : '');
    final backController = TextEditingController(text: card != null ? card['back'] : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(card == null ? 'Nueva Tarjeta' : 'Editar Tarjeta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: frontController, decoration: const InputDecoration(labelText: 'Anverso')),
            TextField(controller: backController, decoration: const InputDecoration(labelText: 'Reverso')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (frontController.text.isNotEmpty && backController.text.isNotEmpty) {
                final cardData = {
                  'front': frontController.text,
                  'back': backController.text,
                  // SRS data inicial
                  'nextReview': Timestamp.now(),
                  'interval': 1.0,
                  'easeFactor': 2.5,
                };
                if (card == null) {
                  FirebaseFirestore.instance
                      .collection('decks')
                      .doc(widget.deckId)
                      .collection('cards')
                      .add(cardData);
                } else {
                  FirebaseFirestore.instance
                      .collection('decks')
                      .doc(widget.deckId)
                      .collection('cards')
                      .doc(card.id)
                      .update(cardData);
                }
                Navigator.pop(ctx);
              }
            },
            child: Text(card == null ? 'Añadir' : 'Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckName),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            tooltip: 'Estudiar Mazo',
            onPressed: () {
               Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => StudyScreen(deckId: widget.deckId),
               ));
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('decks')
            .doc(widget.deckId)
            .collection('cards')
            .snapshots(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No hay tarjetas en este mazo.'));
          }
          final cards = snapshot.data!.docs;
          return ListView.builder(
            itemCount: cards.length,
            itemBuilder: (ctx, index) {
              final card = cards[index];
              return ListTile(
                title: Text(card['front']),
                subtitle: Text(card['back']),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _addOrEditCard(card: card)),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => card.reference.delete()),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addOrEditCard,
        child: const Icon(Icons.add),
      ),
    );
  }
}