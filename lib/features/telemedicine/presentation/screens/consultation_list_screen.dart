import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/widgets.dart';

/// Consultation list screen placeholder
class ConsultationListScreen extends ConsumerWidget {
  const ConsultationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Consultations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Request new consultation
            },
          ),
        ],
      ),
      body: const Center(
        child: EmptyState(
          title: 'No Consultations',
          message: 'Request a consultation with a specialist.',
          icon: Icons.video_call_outlined,
          actionLabel: 'Request Consultation',
        ),
      ),
    );
  }
}
