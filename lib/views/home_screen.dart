import 'package:material_ui/material_ui.dart';

// Home screen
class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // Get theme colors
    Color mainColor = Theme.of(context).colorScheme.primary;
    Color cardColor = Theme.of(context).cardColor;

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

            ],
          ),
        ),
      ),
    );
  }
}

