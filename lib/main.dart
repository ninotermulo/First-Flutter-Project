import 'package:flutter/material.dart';
import 'package:google_maps/google_maps.dart' as gmaps;
import 'dart:async';

void main() {
  runApp(const DistanceApp());
}

class DistanceApp extends StatelessWidget {
  const DistanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Distance Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DistanceHomePage(),
    );
  }
}

class DistanceHomePage extends StatefulWidget {
  const DistanceHomePage({super.key});

  @override
  State<DistanceHomePage> createState() => _DistanceHomePageState();
}

class _DistanceHomePageState extends State<DistanceHomePage> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  bool _isLoading = false;

  // Origin: SPS Compound (Soledad P. Santos)
  // Coordinates: 14.591967646160574, 121.0978692119661
  final String _origin = '14.591967646160574, 121.0978692119661';

  Future<void> _calculateDistance() async {
    final destinationAddress = _controller.text.trim();
    if (destinationAddress.isEmpty) {
      setState(() {
        _result = 'Please enter an address.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final completer = Completer<gmaps.DistanceMatrixResponse>();
      final service = gmaps.DistanceMatrixService();

      final request = gmaps.DistanceMatrixRequest()
        ..origins = [_origin]
        ..destinations = [destinationAddress]
        ..travelMode = gmaps.TravelMode.DRIVING;

      service.getDistanceMatrix(
        request,
        (gmaps.DistanceMatrixResponse? response, gmaps.DistanceMatrixStatus? status) {
          if (status == gmaps.DistanceMatrixStatus.OK && response != null) {
            completer.complete(response);
          } else {
            completer.completeError(status ?? 'Unknown error');
          }
        },
      );

      final response = await completer.future;
      final element = response.rows?[0]?.elements?[0];

      if (element?.status == gmaps.DistanceMatrixElementStatus.OK) {
        final distance = element?.distance?.text;
        final duration = element?.duration?.text;
        setState(() {
          _result = 'Distance: $distance\nDuration: $duration';
        });
      } else {
        setState(() {
          _result = 'Error: ${element?.status}';
        });
      }
    } catch (e) {
      setState(() {
        _result = 'An error occurred: $e\n\nNote: Ensure your API key is correctly set in web/index.html';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Distance Calculator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Origin: SPS Compound (Soledad P. Santos)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter destination address',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _calculateDistance,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Calculate Distance'),
            ),
            const SizedBox(height: 30),
            Text(
              _result,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
