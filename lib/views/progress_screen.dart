
import 'package:material_ui/material_ui.dart';

// Progress screen
class ProgressScreen extends StatelessWidget {

  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return const Center(

      child: Text(
        'My Progress',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),

    );
  }
}
