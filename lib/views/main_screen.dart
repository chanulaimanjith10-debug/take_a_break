
import 'package:material_ui/material_ui.dart';
import 'home_screen.dart';
import 'timer_screen.dart';
import 'routines_screen.dart';
import 'history_screen.dart';
import 'progress_screen.dart';

// Main screen
class MainScreen extends StatefulWidget {

  const MainScreen({super.key});

  @override
  State<MainScreen> createState() {
    return _MainScreenState();
  }
}

// Main screen state
class _MainScreenState extends State<MainScreen> {

  // Selected navigation index
  int selectedIndex = 0;

  // Application screens
  final List<Widget> screens = const [

    HomeScreen(),
    TimerScreen(),
    RoutinesScreen(),
    HistoryScreen(),
    ProgressScreen(),

  ];

  // Screen titles
  final List<String> titles = [

    'Take a Break',
    'Timer',
    'Routines',
    'History',
    'Progress',

  ];

  // Change selected screen
  void changeScreen(int index) {

    setState(() {
      selectedIndex = index;
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // Application title
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
      ),

      // Display selected screen
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      // Bottom navigation bar
      bottomNavigationBar: NavigationBar(

        selectedIndex: selectedIndex,

        onDestinationSelected: changeScreen,

        destinations: const [

          // Home button
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          // Timer button
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Timer',
          ),

          // Routines button
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Routines',
          ),

          // History button
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),

          // Progress button
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),

        ],
      ),
    );
  }
}
