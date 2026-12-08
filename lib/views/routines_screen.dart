import 'package:material_ui/material_ui.dart';

// Routines screen
class RoutinesScreen extends StatelessWidget {

  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return const Center(

      child: Text(
        'Stretch Routines',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),

    );
  }
}
