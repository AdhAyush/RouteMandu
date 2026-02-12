import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


/// About screen with app information, future updates, and acknowledgements
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Logo and Title
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child:Image.asset(
                      'assets/icon/app_icon.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'RouteMandu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.3',
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // About Section
            _buildSection(
              context,
              icon: Icons.info_outline,
              title: 'About the App',
              content: 'RouteMandu is an offline transit navigation app '
                  'designed to help commuters find the best bus routes in Kathmandu. '
                  'Using the advanced routing algorithm, '
                  'the app provides optimal routes with up to 2 transits.\n\n'
                  'All transit data is stored locally on your device, ensuring the app '
                  'works perfectly without an internet connection. Simply select your '
                  'source and destination stops, and let the app find the best routes for you.',
            ),

            const SizedBox(height: 24),

            _buildSection(
              context,
              icon: Icons.add_road_outlined,
              title: 'Help Us Add More Routes',
              content:
              'RouteMandu works fully offline, but our transit data improves with community support.\n\n'
                  'If you know a bus, tempo, or micro-bus route that is missing or incorrect, '
                  'you can help by submitting details online.',
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final uri = Uri.parse(
                      'https://forms.gle/Xtiq4ad1S5oTuu7k8',
                    );

                    try {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not open the form. Please try again later.',
                          ),
                        ),
                      );
                    }
                  },

                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withOpacity(0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.open_in_new, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Suggest a route (Google Form – internet required)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Features Section
            _buildSection(
              context,
              icon: Icons.star_outline,
              title: 'Key Features',
              content: '',
              child: Column(
                children: [
                  _buildFeatureItem(
                    context,
                    icon: Icons.offline_bolt,
                    title: 'Fully Offline',
                    description: 'No internet connection required',
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.route,
                    title: 'Smart Routing',
                    description: 'Optimized algorithm for optimal routes',
                  ),
                  // _buildFeatureItem(
                  //   context,
                  //   icon: Icons.currency_rupee,
                  //   title: 'Fare Estimates',
                  //   description: 'Accurate fare calculations',
                  // ),
                  // _buildFeatureItem(
                  //   context,
                  //   icon: Icons.access_time,
                  //   title: 'Time Estimates',
                  //   description: 'Estimated travel and wait times',
                  // ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.swap_vert,
                    title: 'Transit Support',
                    description: 'Find routes with up to 2 transit',
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.search,
                    title: 'Quick Search',
                    description: 'Fast autocomplete for stops',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Future Updates Section
            _buildSection(
              context,
              icon: Icons.upcoming_outlined,
              title: 'Planned Updates',
              content: '',
              child: Column(
                children: [
                  _buildUpdateItem(context, '🗺️ Interactive map view with route visualization'),
                  _buildUpdateItem(context, '💸 Estimated fare and time integration'),
                  _buildUpdateItem(context, '🚌 Expanded coverage to more routes including tempos and micro-buses'),
                  // _buildUpdateItem(context, '⭐ Favorite routes and frequent destinations'),
                  // _buildUpdateItem(context, '🕐 Real-time bus arrival information'),
                  _buildUpdateItem(context, '📍 GPS-based nearest stop detection'),
                  _buildUpdateItem(context, '🌙 Enhanced dark mode support'),
                  // _buildUpdateItem(context, '🔔 Service disruption notifications'),

                  _buildUpdateItem(context, '🌐 Multi-language support (Nepali)'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Technology Stack Section
            _buildSection(
              context,
              icon: Icons.code,
              title: 'Built With',
              content: 'This app is built using Flutter framework with '
                  'offline-first architecture. Transit data is stored in a local SQLite '
                  'database, and the routing engine uses an optimized implementation. '
                  ,
            ),
            const SizedBox(height: 24),

            // Acknowledgements Section
            _buildSection(
              context,
              icon: Icons.favorite_outline,
              title: 'Acknowledgements',
              content: 'Special thanks to:\n\n'
                  '• Subham Subedi for his Kathmandu bus route map, which served as a helpful reference during the initial drafting and planning phase.\n'
                  '• All bus operators and companies serving Kathmandu\n'
                  '• Beta testers who provided valuable feedback\n\n'
                  'This app is dedicated to making public transportation more '
                  'accessible and convenient for everyone in Kathmandu.\n'

            ),
            const SizedBox(height: 24),

            // Contact Section
            _buildSection(
              context,
              icon: Icons.contact_mail_outlined,
              title: 'Contact & Feedback',
              content: 'Have suggestions or found an issue? We\'d love to hear from you!\n\n'
                  'Email: adhikari.ayush926@gmail.com\n'

                  'Your feedback helps us improve the app for everyone.',
            ),
            const SizedBox(height: 24),

            // License/Copyright
            Center(
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    '© 2026 Kathmandu Bus Routes',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Made with ❤️ in Kathmandu',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Build a section with icon, title, and content
  Widget _buildSection(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String content,
        Widget? child,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (content.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
        if (child != null)
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: child,
          ),
      ],
    );
  }

  /// Build a feature item with icon and description
  Widget _buildFeatureItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String description,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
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

  /// Build a future update item
  Widget _buildUpdateItem(BuildContext context, String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline,
              size: 16,
              color: colorScheme.tertiary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}