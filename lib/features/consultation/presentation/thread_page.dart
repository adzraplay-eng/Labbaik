import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/backend/account_cloud.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../application/consultation_providers.dart';
import '../domain/consultation.dart';
import 'consultation_page.dart';
import 'send_form.dart';

/// One question with its answers and follow-ups, and a box to reply.
class ThreadPage extends ConsumerWidget {
  const ThreadPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pertanyaan')),
      body: SafeArea(
        child: switch (ref.watch(consultationsProvider)) {
          AsyncValue(:final value?) => _thread(
            ref,
            value.where((q) => q.id == id).firstOrNull,
          ),
          AsyncValue(hasError: true) => ErrorView(
            message: 'Pertanyaan tidak bisa dimuat.',
            onRetry: () => ref.invalidate(consultationsOfProvider),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }

  Widget _thread(WidgetRef ref, Consultation? question) {
    if (question == null) {
      return const EmptyView(title: 'Pertanyaan tidak ditemukan');
    }
    final uid = ref.watch(authStateProvider).value?.id;
    // Not a lazy list: scrolling away must not lose a half-written reply.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuestionCard(question: question),
          const SizedBox(height: AppSpacing.md),
          ...switch (ref.watch(messagesProvider(id))) {
            AsyncValue(:final value?) => [
              for (final message in value) ...[
                _MessageCard(message),
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
              ],
            ],
            AsyncValue(hasError: true) => [
              ErrorView(
                message: 'Balasan tidak bisa dimuat.',
                onRetry: () => ref.invalidate(messagesOfProvider),
              ),
            ],
            _ => const [LoadingView()],
          },
          const SizedBox(height: AppSpacing.md),
          SendForm(
            key: ValueKey((uid, id)),
            label: 'Balasan',
            maxLength: 4000,
            send: (text) =>
                ref.read(accountCloudProvider)!.reply(uid!, id, text),
            onSent: () {},
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard(this.message);

  final Message message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LabbaikCard(
      tone: message.fromStaff ? AppTone.mint : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message.fromStaff ? 'Tim Rohis' : 'Kamu',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message.text),
          if (message.reference.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Rujukan: ${message.reference}', style: textTheme.bodySmall),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppDateFormat.fullDate(message.createdAt),
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
