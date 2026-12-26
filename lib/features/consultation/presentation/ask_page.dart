import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/backend/account_cloud.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../domain/consultation.dart';
import 'send_form.dart';

/// The form for a new question.
class AskPage extends ConsumerStatefulWidget {
  const AskPage({super.key});

  @override
  ConsumerState<AskPage> createState() => _AskPageState();
}

class _AskPageState extends ConsumerState<AskPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).value?.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Tanya')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SendForm(
            // A draft never carries over to another account.
            key: ValueKey(uid),
            label: 'Pertanyaanmu',
            maxLength: 2000,
            header: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final category in consultationCategories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) => _category = value,
                validator: (value) => value == null ? 'Pilih kategori.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Pertanyaanmu dibaca oleh tim Rohis dan bisa dibicarakan '
                'dengan guru PAI.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            send: (text) =>
                ref.read(accountCloudProvider)!.ask(uid!, _category!, text),
            onSent: () => context.go(AppRoutes.consultation),
          ),
        ),
      ),
    );
  }
}
