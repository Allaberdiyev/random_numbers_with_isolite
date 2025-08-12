import 'dart:isolate';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class RandomNumbers extends StatefulWidget {
  const RandomNumbers({super.key});

  @override
  State<RandomNumbers> createState() => _RandomNumbersState();
}

class _RandomNumbersState extends State<RandomNumbers> {
  final TextEditingController _controller = TextEditingController();
  String result = '';
  late Isolate _isolate;
  ReceivePort? _receivePort;

  Future<void> _sortNumbers() async {
    final count = int.tryParse(_controller.text.trim());
    if (count == null || count <= 0) {
      setState(() {
        result = 'Iltimos, musbat butun son kiriting!';
      });
      return;
    }

    setState(() {
      result = '';
    });

    final stopwatch = Stopwatch()..start();

    if (_receivePort != null) {
      _receivePort!.close();
      _isolate.kill(priority: Isolate.immediate);
    }

    _receivePort = ReceivePort();
    _isolate = await Isolate.spawn(_sortInIsolate, [
      _receivePort!.sendPort,
      count,
    ]);

    final message = await _receivePort!.first as Map<String, dynamic>;

    stopwatch.stop();
    final elapsed = stopwatch.elapsedMilliseconds / 1000;

    setState(() {
      result =
          'Saralash vaqti: ${elapsed.toStringAsFixed(2)} sekund\n'
          'Dastlabki 10 son: ${message['firstTen']}';
    });

    _receivePort!.close();
    _receivePort = null;
  }

  static void _sortInIsolate(List<dynamic> args) {
    final sendPort = args[0] as SendPort;
    final count = args[1] as int;

    final random = Random();
    final numbers = List.generate(count, (_) => random.nextInt(1000000));
    print(numbers);
    numbers.sort();
    final firstTen = numbers.take(10).toList();

    sendPort.send({'firstTen': firstTen});
  }

  @override
  void dispose() {
    if (_receivePort != null) {
      _receivePort!.close();
    }
    if (_isolate != null) {
      _isolate.kill(priority: Isolate.immediate);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    final tealLight = Colors.teal.shade100;
    final tealDark = Colors.teal.shade700;

    return Scaffold(
      backgroundColor: tealLight,
      appBar: AppBar(
        title: const Text('Katta Sonlarni Saralash'),
        backgroundColor: tealDark,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Nechta son yaratish kerak?',
                labelStyle: TextStyle(
                  color: tealDark,
                  fontWeight: FontWeight.bold,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: tealDark, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: teal, width: 3),
                ),
              ),
              keyboardType: TextInputType.number,
              style: TextStyle(color: tealDark, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _sortNumbers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: tealDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                  shadowColor: teal.shade300,
                ),
                child: const Text(
                  'Saralash',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 180,
              child: Lottie.asset(
                "assets/programming.json",
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: tealDark.withOpacity(0.2),
                      spreadRadius: 3,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Text(
                    result,
                    style: TextStyle(
                      color: tealDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
