// example/lib/screens/home_screen.dart
//
// HomeScreen is the navigation hub for the example application.
//
// It shows all available field types and navigates to dedicated demo screens.
// Each demo screen tests specific features of that field type.

import 'package:flutter/material.dart';
import 'text_demo_screen.dart';
// import 'password_demo_screen.dart';
// import 'phone_demo_screen.dart';
// import 'otp_demo_screen.dart';
// import 'date_demo_screen.dart';
// import 'dropdown_demo_screen.dart';
// import 'file_demo_screen.dart';

/// Home screen showing all available field type demos.
///
/// Provides a grid/list of buttons, each navigating to a dedicated demo
/// for that field type.
///
/// In the final package:
/// - Text field demo: FULLY IMPLEMENTED (Phase 1)
/// - Other field demos: STUBS (will be filled in Phases 2-7)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Form Field'),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Text(
            'Field Type Demos',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a field type to see how it works',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),

          // Field type demo cards
          _DemoCard(
            title: 'Text Field',
            subtitle: 'Basic text input with validation',
            status: '✅ Complete',
            statusColor: Colors.green,
            onTap: () => _navigateTo(context, const TextDemoScreen()),
          ),
          const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'Password Field',
          //   subtitle: 'Password with visibility toggle',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const PasswordDemoScreen()),
          // ),
          // const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'Phone Field',
          //   subtitle: 'Phone with country code picker',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const PhoneDemoScreen()),
          // ),
          // const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'OTP Field',
          //   subtitle: 'One-time password input',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const OtpDemoScreen()),
          // ),
          // const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'Date Field',
          //   subtitle: 'Date picker with multiple modes',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const DateDemoScreen()),
          // ),
          // const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'Dropdown Field',
          //   subtitle: 'Searchable option picker',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const DropdownDemoScreen()),
          // ),
          // const SizedBox(height: 12),
          // _DemoCard(
          //   title: 'File Field',
          //   subtitle: 'File and image picker',
          //   status: '⏳ Coming Soon',
          //   statusColor: Colors.orange,
          //   onTap: () => _navigateTo(context, const FileDemoScreen()),
          // ),
          // const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Navigate to a demo screen.
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

/// Card widget for each field type demo.
///
/// Shows:
/// - Field type name
/// - Brief description
/// - Development phase
/// - Implementation status
/// - Tap to navigate to demo
class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String status;
  final Color statusColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      status,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
