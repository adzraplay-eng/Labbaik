import 'package:flutter/services.dart';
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
  String? _name;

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
            label: 'Pertanyaan',
            hint:
                'Jelaskan pertanyaan atau permasalahan yang ingin '
                'dikonsultasikan secara lengkap.',
            maxLength: 2000,
            header: [
              const Text(
                'Silakan sampaikan pertanyaanmu seputar ajaran Islam. '
                'Pertanyaan akan ditinjau oleh anggota Rohis dan '
                'dikonsultasikan terlebih dahulu kepada guru PAI sebelum '
                'dijawab. Riwayat konsultasi bersifat pribadi dan hanya dapat '
                'dilihat oleh pengguna yang bersangkutan.',
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                maxLength: 60,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama (opsional)',
                  helperText: 'Kosongkan jika ingin anonim.',
                ),
                validator: (value) =>
                    value!.trim().length > 60 ? 'Maksimal 60 karakter.' : null,
                onSaved: (value) => _name = value,
              ),
              const SizedBox(height: AppSpacing.md),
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
            ],
            footer: [
              const SizedBox(height: AppSpacing.sm),
              FormField<bool>(
                initialValue: false,
                validator: (value) =>
                    value! ? null : 'Centang persetujuan dulu.',
                builder: (field) => CheckboxListTile(
                  value: field.value,
                  onChanged: (value) => field.didChange(value),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'Saya memahami bahwa pertanyaan akan diproses oleh '
                    'anggota Rohis dan dikonsultasikan kepada guru PAI.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  subtitle: field.hasError
                      ? Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        )
                      : null,
                ),
              ),
            ],
            send: (text) => ref
                .read(accountCloudProvider)!
                .ask(uid!, _category!, text, name: _name),
            onSent: () => context.go(AppRoutes.consultation),
          ),
        ),
      ),
    );
  }
}
