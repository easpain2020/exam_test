import 'package:flutter/material.dart';

class EditFieldScreen extends StatefulWidget {
  final String title;
  final String initialValue;
  final ValueChanged<String> onSave;
  final TextInputType keyboardType;

  const EditFieldScreen({
    super.key,
    required this.title,
    required this.initialValue,
    required this.onSave,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<EditFieldScreen> createState() => _EditFieldScreenState();
}

class _EditFieldScreenState extends State<EditFieldScreen> {
  late TextEditingController _controller;
  bool _isSaveEnabled = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _controller.addListener(_checkSaveButtonStatus);
  }

  @override
  void dispose() {
    _controller.removeListener(_checkSaveButtonStatus);
    _controller.dispose();
    super.dispose();
  }

  void _checkSaveButtonStatus() {
    final newValue = _controller.text.trim();
    final hasChanged = newValue != widget.initialValue;
    final isNotEmpty = newValue.isNotEmpty;
    setState(() {
      _isSaveEnabled = hasChanged && isNotEmpty;
    });
  }

  void _handleSave() {
    if (_isSaveEnabled) {
      widget.onSave(_controller.text.trim());
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Editar ${widget.title}',
          style: const TextStyle(fontFamily: 'Inter'),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: widget.title,
                labelStyle: const TextStyle(fontFamily: 'Inter'),
                border: const OutlineInputBorder(),
              ),
              keyboardType: widget.keyboardType,
              style: const TextStyle(fontFamily: 'Inter'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSaveEnabled ? _handleSave : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Guardar',
                style: TextStyle(fontFamily: 'Inter', fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
