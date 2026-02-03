import 'package:examen_test/models/category.dart';
import 'package:flutter/material.dart';

class ExamStartDialog extends StatefulWidget {
  final Category category;
  final Function(int selectedTime) onAccept; // Reverted signature

  const ExamStartDialog({
    super.key,
    required this.category,
    required this.onAccept,
  });

  @override
  State<ExamStartDialog> createState() => _ExamStartDialogState();
}

class _ExamStartDialogState extends State<ExamStartDialog> {
  double _selectedTime = 20.0; // Default to 20 minutes

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF8F9FA), // Specified background color
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Text(
        'Va a comenzar un examen',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Theme.of(
            context,
          ).colorScheme.primary, // Montserrat color primary
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Nivel: ${widget.category.name}',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tiempo: ${_selectedTime.round()} minutos',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Slider(
            value: _selectedTime,
            min: 5,
            max: 60,
            divisions: 11, // 5-minute intervals from 5 to 60
            label: '${_selectedTime.round()} min',
            onChanged: (double newValue) {
              setState(() {
                _selectedTime = newValue;
              });
            },
            activeColor: Theme.of(context).colorScheme.primary,
            inactiveColor: Theme.of(context).colorScheme.primary.withAlpha(77),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Dismiss dialog
          },
          child: Text(
            'Cancelar',
            style: TextStyle(
              fontFamily: 'Montserrat',
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(); // Dismiss dialog
            widget.onAccept(
              _selectedTime.round(),
            ); // Call callback with selected time
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'Aceptar',
            style: TextStyle(fontFamily: 'Montserrat', color: Colors.white),
          ),
        ),
      ],
    );
  }
}
