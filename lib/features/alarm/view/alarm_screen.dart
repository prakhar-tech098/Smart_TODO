import 'dart:async';
import 'dart:math';
import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/alarm_service.dart';

class AlarmRingingPage extends StatefulWidget {
  final AlarmSettings alarmSettings;

  const AlarmRingingPage({super.key, required this.alarmSettings});

  @override
  State<AlarmRingingPage> createState() => _AlarmRingingPageState();
}

class _AlarmRingingPageState extends State<AlarmRingingPage> {
  // Puzzle State
  String _puzzleType = 'None';
  bool _isSolved = false;

  // Math State
  String _mathProblem = "";
  int _mathAnswer = 0;
  final TextEditingController _mathController = TextEditingController();
  String? _mathError;

  // Shake State
  StreamSubscription? _accelerometerSub;
  int _shakeCount = 0;
  final int _targetShakes = 15;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _mathController.dispose();
    super.dispose();
  }

  void _loadSettings() {
    final box = LocalStorageService.settingsBox;
    setState(() {
      _puzzleType = box.get('puzzleType', defaultValue: 'None');
    });

    if (_puzzleType == 'Math') _generateMathProblem();
    if (_puzzleType == 'Shake') _startShakeDetection();
  }

  // --- MATH LOGIC ---
  void _generateMathProblem() {
    final rand = Random();
    final a = rand.nextInt(20) + 10; // 10-30
    final b = rand.nextInt(10) + 5;  // 5-15
    setState(() {
      _mathProblem = "$a + $b = ?";
      _mathAnswer = a + b;
    });
  }

  void _checkMathAnswer() {
    if (int.tryParse(_mathController.text.trim()) == _mathAnswer) {
      _stopAlarm();
    } else {
      setState(() => _mathError = "Incorrect, try again!");
      _mathController.clear();
    }
  }

  // --- SHAKE LOGIC ---
  void _startShakeDetection() {
    // ✅ FIX: Use accelerometerEventStream() for newer sensors_plus versions
    _accelerometerSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      // Simple shake detection logic
      if (event.x.abs() > 15 || event.y.abs() > 15 || event.z.abs() > 15) {
        setState(() {
          _shakeCount++;
          if (_shakeCount >= _targetShakes) {
            _stopAlarm();
          }
        });
      }
    });
  }

  // --- ACTIONS ---
  Future<void> _stopAlarm() async {
    setState(() => _isSolved = true);
    await AlarmService.cancel(widget.alarmSettings.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _snoozeAlarm() async {
    // ✅ FIX: Access title via notificationSettings.title
    await AlarmService.snooze(
      id: widget.alarmSettings.id,
      title: widget.alarmSettings.notificationSettings.title,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 🔒 Prevent back button closing
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A), // Dark Slate
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🔔 ANIMATED ICON
                const FaIcon(FontAwesomeIcons.solidBell, size: 60, color: Colors.white),
                const SizedBox(height: 24),

                // ⏰ TIME DISPLAY
                Text(
                  TimeOfDay.fromDateTime(widget.alarmSettings.dateTime).format(context),
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),

                // ✅ FIX: Access title via notificationSettings.title
                Text(
                  widget.alarmSettings.notificationSettings.title,
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),

                const Spacer(),

                // 🧩 PUZZLE AREA
                if (_puzzleType == 'Math') _buildMathPuzzle(),
                if (_puzzleType == 'Shake') _buildShakePuzzle(),
                if (_puzzleType == 'None')
                  const Text("Tap Stop to dismiss", style: TextStyle(color: Colors.white54)),

                const Spacer(),

                // 🔘 ACTION BUTTONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // SNOOZE
                    TextButton.icon(
                      onPressed: _snoozeAlarm,
                      icon: const Icon(Icons.snooze, color: Colors.white70),
                      label: const Text("Snooze", style: TextStyle(color: Colors.white70)),
                    ),

                    // STOP (Only active if 'None' or Solved)
                    if (_puzzleType == 'None')
                      FloatingActionButton.extended(
                        onPressed: _stopAlarm,
                        backgroundColor: Colors.redAccent,
                        icon: const Icon(Icons.stop),
                        label: const Text("STOP"),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMathPuzzle() {
    return Column(
      children: [

        const Text("Solve to Stop", style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text(_mathProblem, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        TextField(
          controller: _mathController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black, fontSize: 20),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: "?",
            errorText: _mathError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _checkMathAnswer,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
          child: const Text("Submit", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildShakePuzzle() {
    return Column(
      children: [

        const Text("Shake to Stop!", style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(height: 24),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 100,
              width: 100,
              child: CircularProgressIndicator(
                value: _shakeCount / _targetShakes,
                strokeWidth: 8,
                color: Colors.orange,
                backgroundColor: Colors.white10,
              ),
            ),
            Text("$_shakeCount / $_targetShakes", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
      ],
    );
  }
}