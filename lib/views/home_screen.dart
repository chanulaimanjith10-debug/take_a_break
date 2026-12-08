import 'package:material_ui/material_ui.dart';

// Home screen
class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // Get theme colors
    Color mainColor = Theme.of(context).colorScheme.primary;
    Color cardColor = Theme.of(context).cardColor;

    // Daily goal values
    int dailyGoal = 4;
    int completedBreaks = 0;

    double goalProgress = completedBreaks / dailyGoal;

    return Scaffold(

      // Application title
      appBar: AppBar(
        title: const Text('Take a Break'),
      ),

      // Home screen content
      body: SingleChildScrollView(

        child: Padding(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // Welcome text
              const Text(
                'Hello there!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              // Welcome message
              const Text(
                'Small breaks, healthier days.',
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 25),

              // Break timer card
              Container(

                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),

                child: Column(

                  children: [

                    // Timer title
                    const Text(
                      'Next Break',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Circular timer
                    SizedBox(

                      width: 200,
                      height: 200,

                      child: Stack(

                        alignment: Alignment.center,

                        children: [

                          // Timer circle
                          SizedBox(
                            width: 200,
                            height: 200,

                            child: CircularProgressIndicator(
                              value: 1.0,
                              strokeWidth: 9,
                              color: mainColor,
                            ),
                          ),

                          // Timer text
                          const Column(

                            mainAxisSize: MainAxisSize.min,

                            children: [

                              Text(
                                '45:00',
                                style: TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(
                                'Focus time',
                                style: TextStyle(fontSize: 14),
                              ),

                            ],
                          ),

                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Start timer button
                    SizedBox(

                      width: double.infinity,
                      height: 50,

                      child: FilledButton.icon(

                        onPressed: null,

                        icon: const Icon(Icons.play_arrow),

                        label: const Text(
                          'Start Timer',
                          style: TextStyle(fontSize: 16),
                        ),

                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Quick breaks title
              const Text(
                'Quick Breaks',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // Quick break cards
              Row(

                children: [

                  // Eye rest card
                  Expanded(

                    child: Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          // Eye rest icon
                          Icon(
                            Icons.visibility_outlined,
                            size: 32,
                            color: mainColor,
                          ),

                          const SizedBox(height: 12),

                          // Eye rest title
                          const Text(
                            'Eye Rest',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Eye rest duration
                          const Text(
                            '20 seconds',
                            style: TextStyle(fontSize: 13),
                          ),

                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Guided stretch card
                  Expanded(

                    child: Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          // Stretch icon
                          Icon(
                            Icons.accessibility_new,
                            size: 32,
                            color: mainColor,
                          ),

                          const SizedBox(height: 12),

                          // Stretch title
                          const Text(
                            'Stretch',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Stretch description
                          const Text(
                            'Guided exercise',
                            style: TextStyle(fontSize: 13),
                          ),

                        ],
                      ),
                    ),
                  ),

                ],
              ),

              const SizedBox(height: 25),

              // Daily goal card
              Container(

                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    // Daily goal header
                    Row(

                      children: [

                        // Goal icon
                        Icon(
                          Icons.flag_outlined,
                          size: 28,
                          color: mainColor,
                        ),

                        const SizedBox(width: 10),

                        // Goal title
                        const Text(
                          'Daily Goal',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Spacer(),

                        // Completed break count
                        Text(
                          '$completedBreaks/$dailyGoal',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: mainColor,
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 20),

                    // Daily goal progress bar
                    ClipRRect(

                      borderRadius: BorderRadius.circular(10),

                      child: LinearProgressIndicator(

                        value: goalProgress,
                        minHeight: 10,
                        color: mainColor,

                        backgroundColor:
                        Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,

                      ),
                    ),

                    const SizedBox(height: 15),

                    // Daily goal message
                    Text(
                      'Complete $dailyGoal breaks today.',
                      style: const TextStyle(fontSize: 14),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 20),

            ],
          ),
        ),
      ),
    );
  }
}
