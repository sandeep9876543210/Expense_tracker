import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({Key? key}) : super(key: key);

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final _controller = TextEditingController();
  final storage = const FlutterSecureStorage();

  String? _savedPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    _savedPin = await storage.read(key: 'app_pin');
    setState(() {});
  }

  Future<void> _setPin(String pin) async {
    await storage.write(key: 'app_pin', value: pin);
    setState(() => _savedPin = pin);
  }

  void _checkPin() {
    if (_savedPin == null) {
      _setPin(_controller.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PIN set successfully!")),
      );
    } else if (_controller.text == _savedPin) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wrong PIN! Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network('https://git-sicherheit.de/media/story_section_image/25526/img-01-kmu-cybersecurity.jpg',),
              SizedBox(height: 20,),
              Text(_savedPin == null ? "Set App PIN" : "Enter PIN",
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "PIN",
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _checkPin,
                child: Text(_savedPin == null ? "Set PIN" : "Unlock"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
