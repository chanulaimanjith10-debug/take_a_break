import 'package:material_ui/material_ui.dart';
import 'eye_rest_screen.dart';
import 'stretch_screen.dart';

class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final mainColor = theme.colorScheme.primary;

    return SingleChildScrollView(

      padding: const EdgeInsets.all(20),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // ==================== WELCOME SECTION ====================

          const Text(
            'Hello there!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Small breaks, healthier days.',
            style: TextStyle(
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 24),

          // ==================== NEXT BREAK TIMER CARD ====================

          Card(

            color: theme.cardColor,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),

            child: Padding(

              padding: const EdgeInsets.all(24),

              child: Column(

                children: [

                  const Text(
                    'Next Break',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================== CIRCULAR TIMER ====================

                  Container(

                    width: 180,
                    height: 180,

                    decoration: BoxDecoration(

                      shape: BoxShape.circle,

                      border: Border.all(
                        color: mainColor,
                        width: 8,
                      ),

                    ),

                    child: const Column(

                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      children: [

                        Text(
                          '45:00',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          'Focus time',
                          style: TextStyle(
                            fontSize: 14,
                          ),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================== START TIMER BUTTON ====================

                  SizedBox(

                    width: double.infinity,
                    height: 48,

                    child: FilledButton.icon(

                      onPressed: null,

                      icon: const Icon(
                        Icons.play_arrow,
                      ),

                      label: const Text(
                        'Start Timer',
                      ),

                    ),
                  ),

                ],
              ),
            ),
          ),

          const SizedBox(height: 26),

          // ==================== QUICK BREAKS SECTION ====================

          const Text(
            'Quick Breaks',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Row(

            children: [

              // ==================== EYE REST CARD ====================

              Expanded(

                child: Card(

                  color: theme.cardColor,

                  clipBehavior: Clip.antiAlias,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: InkWell(

                    onTap: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (context) =>
                          const EyeRestScreen(),

                        ),
                      );
                    },

                    child: Padding(

                      padding: const EdgeInsets.all(18),

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Icon(
                            Icons.visibility_outlined,
                            color: mainColor,
                            size: 30,
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Eye Rest',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            '20 seconds',
                            style: TextStyle(
                              fontSize: 12,
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // ==================== GUIDED STRETCH CARD ====================

              Expanded(

                child: Card(

                  color: theme.cardColor,

                  clipBehavior: Clip.antiAlias,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: InkWell(

                    onTap: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (context) =>
                          const StretchScreen(),

                        ),
                      );
                    },

                    child: Padding(

                      padding: const EdgeInsets.all(18),

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Icon(
                            Icons.accessibility_new,
                            color: mainColor,
                            size: 30,
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Stretch',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            'Guided exercise',
                            style: TextStyle(
                              fontSize: 12,
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ),

            ],
          ),

          const SizedBox(height: 26),

          // ==================== DAILY GOAL SECTION ====================

          const Text(
            'Daily Goal',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Card(

            color: theme.cardColor,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),

            child: Padding(

              padding: const EdgeInsets.all(20),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Row(

                    children: [

                      Icon(
                        Icons.flag_outlined,
                        color: mainColor,
                        size: 26,
                      ),

                      const SizedBox(width: 10),

                      const Expanded(

                        child: Text(
                          'Breaks Completed',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        '0 / 4',
                        style: TextStyle(
                          color: mainColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    ],
                  ),

                  const SizedBox(height: 16),

                  LinearProgressIndicator(

                    value: 0,

                    minHeight: 8,

                    borderRadius: BorderRadius.circular(10),

                    color: mainColor,

                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Complete 4 breaks today.',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),

                ],
              ),
            ),
          ),

        ],
      ),
    );
  }
}