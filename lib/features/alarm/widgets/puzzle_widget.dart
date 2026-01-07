import 'dart:math';
import 'package:flutter/material.dart';

class SimpleMathPuzzle extends StatefulWidget {
  final VoidCallback onSolved;

  const SimpleMathPuzzle({super.key, required this.onSolved});

  @override
  State<SimpleMathPuzzle> createState() => _SimpleMathPuzzleState();
}

class _SimpleMathPuzzleState extends State<SimpleMathPuzzle> {
  final TextEditingController _controller = TextEditingController();
  late int _num1;
  late int _num2;
  late String _operator;
  late int _correctAnswer;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _generatePuzzle();
  }

  void _generatePuzzle() {
    final random = Random();
    // Generate numbers between 10 and 50 to make it slightly challenging
    _num1 = random.nextInt(40) + 10;
    _num2 = random.nextInt(40) + 10;

    // Randomly choose addition or multiplication for variety
    // 0 = Addition, 1 = Subtraction, 2 = Multiplication (keep numbers small for *)
    final opType = random.nextInt(2);

    setState(() {
      if (opType == 0) {
        _operator = "+";
        _correctAnswer = _num1 + _num2;
      } else {
        _operator = "-";
        // Ensure result is positive for simplicity
        if (_num1 < _num2) {
          final temp = _num1;
          _num1 = _num2;
          _num2 = temp;
        }
        _correctAnswer = _num1 - _num2;
      }
      _controller.clear();
      _errorText = null;
    });
  }

  void _checkAnswer() {
    final input = int.tryParse(_controller.text.trim());

    if (input == _correctAnswer) {
      // Success! Trigger the callback (stops alarm)
      widget.onSolved();
    } else {
      // Failure! Shake effect or error message
      setState(() {
        _errorText = "Incorrect! Try again.";
        _controller.clear();
      });
      // Optional: Generate a NEW puzzle if they fail?
      // Uncomment below to force a new problem on error:
      // _generatePuzzle();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "WAKE UP!",
              style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "$_num1 $_operator $_num2 = ??",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true, // Keyboard pops up automatically
              style: const TextStyle(color: Colors.white, fontSize: 24),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: "?",
                hintStyle: TextStyle(color: Colors.grey[600]),
                errorText: _errorText,
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _checkAnswer(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _checkAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "STOP ALARM",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}