import 'package:material_ui/material_ui.dart';

// Timer screen
class TimerScreen extends StatelessWidget {

  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return const Center(

      child: Text(
        'Break Timer',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),

    );
  }
}
