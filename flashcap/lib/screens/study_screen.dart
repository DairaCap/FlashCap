import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';





// Pantalla de Estudio (SRS)
class StudyScreen extends StatefulWidget {
  final String deckId;
  const StudyScreen({super.key, required this.deckId});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<DocumentSnapshot> _studyQueue = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _loadCardsToStudy();
  }

  void _loadCardsToStudy() async {
    final now = Timestamp.now();
    final snapshot = await FirebaseFirestore.instance
        .collection('decks')
        .doc(widget.deckId)
        .collection('cards')
        .where('nextReview', isLessThanOrEqualTo: now)
        .get();
    
    setState(() {
      _studyQueue = snapshot.docs;
      _studyQueue.shuffle(); // Aleatorizar el orden
      _isLoading = false;
    });
  }

  // Implementación del algoritmo SM-2
  void _updateCard(int quality) {
    if (_currentIndex >= _studyQueue.length) return;

    final card = _studyQueue[_currentIndex];
    double oldEaseFactor = card['easeFactor'];
    double oldInterval = card['interval'];

    double newEaseFactor;
    double newInterval;

    if (quality < 3) { // Difícil
      newInterval = 1;
      newEaseFactor = oldEaseFactor; // No cambia el factor de facilidad
    } else { // Dudé o Fácil
      newEaseFactor = oldEaseFactor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
      if (newEaseFactor < 1.3) newEaseFactor = 1.3;

      if (oldInterval == 1) {
        newInterval = 6;
      } else {
        newInterval = (oldInterval * newEaseFactor).round().toDouble();
      }
    }
    
    final nextReviewDate = DateTime.now().add(Duration(days: newInterval.toInt()));

    card.reference.update({
      'easeFactor': newEaseFactor,
      'interval': newInterval,
      'nextReview': Timestamp.fromDate(nextReviewDate),
    });

    _goToNextCard();
  }

  void _goToNextCard() {
    setState(() {
      if (_currentIndex < _studyQueue.length - 1) {
        _currentIndex++;
        _isFlipped = false;
      } else {
        // Fin de la sesión
        _currentIndex = _studyQueue.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_studyQueue.isEmpty || _currentIndex >= _studyQueue.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Estudio')),
        body: const Center(
          child: Text('¡Felicidades! Has repasado todo por hoy.', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
        ),
      );
    }

    final card = _studyQueue[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Estudiando (${_currentIndex + 1}/${_studyQueue.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isFlipped = !_isFlipped),
                child: Card(
                  elevation: 8,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        _isFlipped ? card['back'] : card['front'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_isFlipped)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildResponseButton('Difícil', Colors.red, 1),
                  _buildResponseButton('Dudé', Colors.orange, 3),
                  _buildResponseButton('Fácil', Colors.green, 5),
                ],
              )
            else
              const Center(child: Text('Toca la tarjeta para ver la respuesta')),
          ],
        ),
      ),
    );
  }

  Widget _buildResponseButton(String text, Color color, int quality) {
    return ElevatedButton(
      onPressed: () => _updateCard(quality),
      style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}