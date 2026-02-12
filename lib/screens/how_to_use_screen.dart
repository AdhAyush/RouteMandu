import 'package:flutter/material.dart';

class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Use'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIntro(context),
            const SizedBox(height: 24),

            _buildStep(
              context,
              step: 1,
              icon: Icons.trip_origin,
              title: 'Select Source Stop',
              description:
              'Tap on the "From (Source)" field and start typing the name of your bus stop. '
                  'Choose the correct stop from the suggestions list.',
            ),

            _buildStep(
              context,
              step: 2,
              icon: Icons.location_on,
              title: 'Select Destination Stop',
              description:
              'Tap on the "To (Destination)" field and select where you want to go.',
            ),

            _buildStep(
              context,
              step: 3,
              icon: Icons.swap_vert,
              title: 'Swap Stops (Optional)',
              description:
              'If you entered stops in the wrong order, tap the swap button to switch source and destination.',
            ),

            _buildStep(
              context,
              step: 4,
              icon: Icons.search,
              title: 'Find Routes',
              description:
              'Tap the "Find Routes" button. RouteMandu will calculate the best available routes '
                  'with up to 2 transfers — completely offline.',
            ),

            _buildStep(
              context,
              step: 5,
              icon: Icons.directions_bus,
              title: 'View Route Results',
              description:
              'Each card shows a possible journey. The color badge indicates the number of transfers.',
            ),

            _buildStep(
              context,
              step: 6,
              icon: Icons.expand_more,
              title: 'View Detailed Stops',
              description:
              'Tap on a route card to expand it and see all intermediate stops for each bus.',
            ),

            const SizedBox(height: 24),

            _buildTipsSection(context),

            const SizedBox(height: 24),
            _buildDisclaimerSection(context),

            const SizedBox(height: 24),

            Center(
              child: Text(
                'That’s it! Simple, fast, and offline 🚍',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'RouteMandu helps you find the best bus routes in Kathmandu — even without internet.\n\n'
                  'Follow the steps below to plan your journey.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(
      BuildContext context, {
        required int step,
        required IconData icon,
        required String title,
        required String description,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: colorScheme.primary,
                child: Text(
                  '$step',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Icon(icon, color: colorScheme.primary),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb_outline, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Helpful Tips',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _tipItem('Routes work fully offline once the app is installed'),
        _tipItem('Try different nearby stops if no route appears'),
        _tipItem('Fewer transfers usually mean a smoother journey'),
      ],
    );
  }

  Widget _tipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

Widget _buildDisclaimerSection(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;

  final warningColor = Colors.amber.shade700;
  final warningBg = Colors.amber.shade100;
  final warningBorder = Colors.amber.shade600;

  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: warningBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: warningBorder,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: warningColor,
            ),
            const SizedBox(width: 8),
            Text(
              'Important Notice',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: warningColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
        'RouteMandu is currently in its preliminary stage of development. '
        'Due to the complexity of Kathmandu’s public transportation system, '
        'it is not yet feasible to include complete and perfectly accurate '
        'information for all bus stops, routes, micro-buses, and tempo services.\n\n'
        'Many bus, micro-bus, and tempo routes are currently missing, and we are '
        'actively working to collect more route data and make the system more robust.\n\n'
        'If a particular stop or route is not available, please try searching '
        'using nearby or alternative stops.\n\n'
        'Some suggested routes may involve short walking distances, especially '
        'during transfers. Please confirm such details before boarding a bus.\n\n'
        'In certain cases, buses may not stop at all listed stops. We sincerely '
        'apologize for any inconvenience and recommend confirming the nearest '
        'stopping point with the bus conductor.\n\n'
        'We are actively working to improve route accuracy and expand coverage '
        'in upcoming updates. If you do not find a route you regularly use, '
        'please help us improve by submitting route details through the form '
        'available in the About section.\n\n'
        'For feedback or suggestions, contact us at:\n'
        'adhikari.ayush926@gmail.com',


        style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: colorScheme.onSurface.withOpacity(0.85),
          ),
        ),
      ],
    ),
  );
}
