import 'package:material_ui/material_ui.dart';

// History screen
class HistoryScreen extends StatelessWidget {

  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return const Center(

      child: Text(
        'Break History',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),

    );
  }
}
