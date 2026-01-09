import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';

/// Help and Support screen
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // FAQ Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Frequently Asked Questions', style: AppTextStyles.h4),
                  const Divider(),
                  _FAQItem(
                    question: 'How do I start a BiliNorm calculation?',
                    answer: 'Tap "New BiliNorm" on the dashboard, enter patient data and TSB level, then tap Calculate.',
                  ),
                  _FAQItem(
                    question: 'How accurate are the threshold calculations?',
                    answer: 'BiliNorm uses Indonesian National Guidelines for term and preterm infants with 98% accuracy.',
                  ),
                  _FAQItem(
                    question: 'Can I use the app offline?',
                    answer: 'Yes, BiliNorm calculations work offline. Patient data will sync when connected.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Contact Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contact Us', style: AppTextStyles.h4),
                  const Divider(),
                  _ContactItem(
                    icon: Icons.email,
                    label: 'Email Support',
                    value: 'support@airbilinest.com',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening email...')),
                      );
                    },
                  ),
                  _ContactItem(
                    icon: Icons.phone,
                    label: 'Phone Support',
                    value: '+62 21 1234 5678',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening phone...')),
                      );
                    },
                  ),
                  _ContactItem(
                    icon: Icons.chat,
                    label: 'Live Chat',
                    value: 'Available 24/7',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening chat...')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Resources Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resources', style: AppTextStyles.h4),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.book, color: AppColors.primary),
                    title: const Text('User Guide'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening user guide...')),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.video_library, color: AppColors.primary),
                    title: const Text('Video Tutorials'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening tutorials...')),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.science, color: AppColors.primary),
                    title: const Text('Clinical Guidelines'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening guidelines...')),
                      );
                    },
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

class _FAQItem extends StatefulWidget {
  final String question;
  final String answer;

  const _FAQItem({required this.question, required this.answer});

  @override
  State<_FAQItem> createState() => _FAQItemState();
}

class _FAQItemState extends State<_FAQItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(widget.question, style: AppTextStyles.bodyMedium),
          trailing: Icon(
            _isExpanded ? Icons.expand_less : Icons.expand_more,
            color: AppColors.textSecondary,
          ),
          onTap: () => setState(() => _isExpanded = !_isExpanded),
        ),
        if (_isExpanded)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              widget.answer,
              style: AppTextStyles.caption,
            ),
          ),
      ],
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: AppTextStyles.bodyMedium),
      subtitle: Text(value, style: AppTextStyles.caption),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
