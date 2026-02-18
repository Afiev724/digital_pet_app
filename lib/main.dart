import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  final List<String> _activities = <String>['Run', 'Sleep', 'Play'];
  String _selectedActivity = 'Run';
  final TextEditingController _nameController = TextEditingController();
  Timer? _hungerTimer;
  DateTime? _winStartTime;
  bool _hasWon = false;
  bool _hasLost = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = petName;
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {
        _applyHungerDelta(5);
        _evaluateEndConditions();
      });
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _playWithPet() {
    setState(() {
      _applyHappinessDelta(10);
      _applyHungerDelta(5);
      _evaluateEndConditions();
    });
  }

  void _feedPet() {
    setState(() {
      _applyHungerDelta(-10);
      _applyHappinessDelta(hungerLevel < 30 ? -20 : 10);
      _evaluateEndConditions();
    });
  }

  void _applyHappinessDelta(int delta) {
    happinessLevel = (happinessLevel + delta).clamp(0, 100);
  }

  void _applyHungerDelta(int delta) {
    hungerLevel = (hungerLevel + delta).clamp(0, 100);
    if (hungerLevel >= 100) {
      _applyHappinessDelta(-20);
    }
  }

  String _getMoodText() {
    if (happinessLevel > 70) {
      return 'Happy';
    }
    if (happinessLevel < 30) {
      return 'Unhappy';
    }
    return 'Neutral';
  }

  String _getMoodEmoji() {
    if (happinessLevel > 70) {
      return '😄';
    }
    if (happinessLevel < 30) {
      return '😟';
    }
    return '😐';
  }

  Color _moodColor(double happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  void _setPetName() {
    final String nextName = _nameController.text.trim();
    if (nextName.isEmpty) {
      return;
    }
    setState(() {
      petName = nextName;
    });
  }

  void _evaluateEndConditions() {
    if (_hasWon || _hasLost) {
      return;
    }

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _hasLost = true;
      _showEndDialog('Game Over', 'Your pet is too hungry and unhappy.');
      return;
    }

    if (happinessLevel > 80) {
      _winStartTime ??= DateTime.now();
      final Duration elapsed = DateTime.now().difference(_winStartTime!);
      if (elapsed >= const Duration(minutes: 3)) {
        _hasWon = true;
        _showEndDialog('You Win!', 'Your pet stayed happy for 3 minutes.');
      }
    } else {
      _winStartTime = null;
    }
  }

  void _showEndDialog(String title, String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: 'Pet Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _setPetName,
              child: const Text('Set Name'),
            ),
            SizedBox(height: 16.0),
            Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 24.0),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel.toDouble()),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/pet_image.png',
                width: 160.0,
                height: 160.0,
              ),
            ),
            SizedBox(height: 12.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Mood: ${_getMoodText()} ',
                  style: const TextStyle(fontSize: 20.0),
                ),
                Text(
                  _getMoodEmoji(),
                  style: const TextStyle(fontSize: 22.0),
                ),
              ],
            ),
            SizedBox(height: 16.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Energy', style: TextStyle(fontSize: 18.0)),
                  SizedBox(height: 8.0),
                  LinearProgressIndicator(
                    value: happinessLevel / 100,
                    minHeight: 12.0,
                    backgroundColor: Colors.grey.shade300,
                    color: Colors.blueAccent,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.0),
            Text('Happiness Level: $happinessLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Hunger Level: $hungerLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: DropdownButtonFormField<String>(
                value: _selectedActivity,
                decoration: const InputDecoration(
                  labelText: 'Activity',
                  border: OutlineInputBorder(),
                ),
                items: _activities
                    .map(
                      (String activity) => DropdownMenuItem<String>(
                        value: activity,
                        child: Text(activity),
                      ),
                    )
                    .toList(),
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _selectedActivity = value;
                  });
                },
              ),
            ),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
          ],
        ),
      ),
    );
  }
}
