import 'package:flutter/material.dart';

/// Privacy Policy screen displaying the app's privacy practices
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with dates
            Center(
              child: Column(
                children: [
                  Text(
                    'Privacy Policy for RouteMandu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Effective Date: January 10, 2026',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  Text(
                    'Last Updated: January 25, 2026',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),

            // Introduction
            _buildIntroduction(context),
            const SizedBox(height: 24),

            // Section 1: Information Collection
            _buildSection(
              context,
              number: '1',
              title: 'Information Collection and Use',
              icon: Icons.info_outline,
              content: 'RouteMandu is designed with privacy in mind:',
              bullets: [
                'We do not collect personal information during normal app usage',
                'We do not track user behavior or location',
                'We do not require user accounts, registration, or login',
                'We do not store search history or user preferences on external servers',
              ],

            ),
            const SizedBox(height: 20),

            _buildSection(
              context,
              number: '2',
              title: 'User-Submitted Route Information (Optional)',
              icon: Icons.edit_note_outlined,
              content:
              'RouteMandu provides an optional route contribution feature through a Google Form accessible from the About section.',
              bullets: [
                'Users may voluntarily submit route details such as vehicle type, operator name, and route stops',
                'Providing an email address is optional and requested only for follow-up clarification if necessary',
                'Submitting route information is completely optional and not required to use the app',
                'RouteMandu does not store or process submitted form data internally',
                'Submitted data is handled according to Google Forms’ privacy policy',
              ],
              footer:
              'If you do not submit this form, no personal data is collected from you.',
            ),
            const SizedBox(height: 20),
            // Section 2: Data Storage
            _buildSection(
              context,
              number: '3',
              title: 'Data Storage',
              icon: Icons.storage_outlined,
              content: 'All transit data (bus routes, stops, schedules, and fare information) is:',
              bullets: [
                'Preloaded within the application',
                'Stored locally on your device only',
                'Never transmitted to external servers',
                'Completely accessible offline',
              ],
            ),
            const SizedBox(height: 20),

            // Section 3: Permissions
            _buildSection(
              context,
              number: '4',
              title: 'Permissions',
              icon: Icons.lock_outline,
              content: 'RouteMandu requires minimal permissions to function:',
              bullets: [
                'Storage Access: Only to read the preloaded transit database stored within the app',
                'No sensitive permissions: We do not request location, camera, contacts, microphone, or any other sensitive device permissions',
              ],
            ),
            const SizedBox(height: 20),

            // Section 4: Third-Party Services
            _buildSection(
              context,
              number: '5',
              title: 'Third-Party Services',
              icon: Icons.block,
              content: 'RouteMandu does not integrate with:',
              bullets: [
                'Analytics services',
                'Advertising networks',
                'Crash reporting tools',
                'Social media platforms',
                'Any external APIs or services that collect user data',
              ],
            ),
            const SizedBox(height: 20),

            // Section 5: Internet Connectivity
            _buildSection(
              context,
              number: '6',
              title: 'Internet Connectivity',
              icon: Icons.wifi_off_outlined,
              content: 'The app functions entirely offline:',
              bullets: [
                'No internet connection is required for core functionality',
                'The app does not transmit any data over the network',
                'All features work without network access',
              ],
            ),
            const SizedBox(height: 20),

            // Section 6: Children's Privacy
            _buildSection(
              context,
              number: '7',
              title: 'Children\'s Privacy',
              icon: Icons.child_care_outlined,
              content: 'RouteMandu is safe for all ages and complies with COPPA:',
              bullets: [
                'We do not knowingly collect information from children under 13',
                'Since we do not collect any information at all, there is no risk to children\'s privacy',
                'Parents can confidently allow children to use this app',
              ],
            ),
            const SizedBox(height: 20),

            // Section 7: Data Security
            _buildSection(
              context,
              number: '8',
              title: 'Data Security',
              icon: Icons.security_outlined,
              content: 'Because RouteMandu does not collect, transmit, or store user data on external servers, there is no risk of:',
              bullets: [
                'Unauthorized data access',
                'Data breaches',
                'Information sharing with third parties',
                'Data misuse or abuse',
              ],
              footer: 'Your transit searches and app usage remain completely private on your device.',
            ),
            const SizedBox(height: 20),

            // Section 8: Your Rights
            _buildSection(
              context,
              number: '9',
              title: 'Your Rights',
              icon: Icons.gavel_outlined,
              content: 'Since no personal data is collected, there is no user data to:',
              bullets: [
                'Access',
                'Modify',
                'Delete',
                'Export',
                'Port to another service',
              ],
              footer: 'You maintain complete control over the app by simply using or uninstalling it from your device.',
            ),
            const SizedBox(height: 20),

            // Section 9: Changes to Policy
            _buildSection(
              context,
              number: '10',
              title: 'Changes to This Privacy Policy',
              icon: Icons.update_outlined,
              content: 'We may update this Privacy Policy from time to time. When we make changes, we will:',
              bullets: [
                'Update the "Last Updated" date at the top of this policy',
                'Post the updated policy on our GitHub repository',
                'Update the policy in our Google Play Store listing',
                'Notify users through the app if changes are significant',
              ],
            ),
            const SizedBox(height: 20),

            // Section 10: Compliance
            _buildSection(
              context,
              number: '11',
              title: 'Compliance',
              icon: Icons.verified_user_outlined,
              content: 'This Privacy Policy complies with:',
              bullets: [
                'Google Play Store data safety and privacy requirements',
                'General Data Protection Regulation (GDPR) principles',
                'California Consumer Privacy Act (CCPA) where applicable',
                'Children\'s Online Privacy Protection Act (COPPA)',
              ],
            ),
            const SizedBox(height: 20),

            // Data Safety Summary
            _buildDataSafetyTable(context),
            const SizedBox(height: 20),

            // Contact Section
            _buildSection(
              context,
              number: '12',
              title: 'Contact Information',
              icon: Icons.contact_mail_outlined,
              content: 'For questions, concerns, or feedback regarding this Privacy Policy, please contact us:',
              bullets: [
                'Email: adhikari.ayush926@gmail.com',
                'App Name: RouteMandu',

              ],
              footer: 'We typically respond to privacy inquiries within 48 hours.',
            ),
            const SizedBox(height: 24),

            // Acknowledgment
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.primary.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Acknowledgment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'By using RouteMandu, you acknowledge that you have read, understood, and agree to this Privacy Policy.',
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withOpacity(0.8),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thank you for trusting RouteMandu with your transit navigation needs while respecting your privacy.',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Footer
            Center(
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'Version 1.0.3',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Policy ID: RM-PP-2026-01',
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

  Widget _buildIntroduction(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.privacy_tip_outlined,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Introduction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'RouteMandu ("we," "our," or "the app") is committed to protecting your privacy. '
                'This Privacy Policy explains how RouteMandu handles information when you use our '
                'offline transit navigation application for Kathmandu bus routes.',
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, {
        required String number,
        required String title,
        required IconData icon,
        required String content,
        required List<String> bullets,
        String? footer,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
            Icon(icon, color: colorScheme.primary, size: 24),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (content.isNotEmpty)
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              if (content.isNotEmpty) const SizedBox(height: 8),
              ...bullets.map((bullet) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        bullet,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
              if (footer != null) ...[
                const SizedBox(height: 8),
                Text(
                  footer,
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataSafetyTable(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.table_chart,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Data Safety Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 44),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildTableRow(
                  context,
                  'Data Collection',
                  '✅ No data collected',
                  isHeader: true,
                ),
                _buildTableRow(
                  context,
                  'Data Sharing',
                  '✅ No data shared',
                ),
                _buildTableRow(
                  context,
                  'Data Encryption',
                  'N/A (no data transmitted)',
                ),
                _buildTableRow(
                  context,
                  'Request Data Deletion',
                  'N/A (no data collected)',
                ),
                _buildTableRow(
                  context,
                  'Offline Functionality',
                  '✅ Works completely offline',
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableRow(
      BuildContext context,
      String category,
      String status, {
        bool isHeader = false,
        bool isLast = false,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isHeader
            ? colorScheme.primaryContainer.withOpacity(0.3)
            : null,
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isHeader ? FontWeight.w600 : FontWeight.normal,
                  color: colorScheme.onSurface.withOpacity(0.8),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isHeader ? FontWeight.w600 : FontWeight.normal,
                  color: colorScheme.onSurface.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}