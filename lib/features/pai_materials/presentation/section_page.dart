import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/backend/account_cloud.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../application/materials_provider.dart';
import '../domain/pai_material.dart';

/// Files being downloaded, so a second tap does not open them twice.
final _downloading = <String>{};

/// One section of a class: what the admins published, newest first. Changes show while the page is open.
class SectionPage extends ConsumerWidget {
  const SectionPage({super.key, required this.grade, required this.section});

  final String grade;
  final PaiSection section;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    PaiMaterial material,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
    if (material.fileParts == 0) {
      if (!await ref.read(linkOpenerProvider)(material.link)) {
        say('Tautan tidak bisa dibuka.');
      }
      return;
    }
    // Taken now: the page may be gone when the download finishes.
    final cloud = ref.read(accountCloudProvider);
    final openPdf = ref.read(pdfOpenerProvider);
    if (!_downloading.add(material.fileId)) {
      // The first message has gone by now on a slow connection.
      messenger.hideCurrentSnackBar();
      say('Masih mengunduh...');
      return;
    }
    say('Mengunduh PDF...');
    var opened = false;
    try {
      final bytes = await cloud!.file(material.fileId, material.fileParts);
      opened = await openPdf(material.fileName, bytes);
    } catch (_) {
      // Reported below.
    } finally {
      _downloading.remove(material.fileId);
    }
    messenger.hideCurrentSnackBar();
    if (!opened) {
      say('PDF tidak bisa dibuka. Periksa internet dan aplikasi pembaca PDF.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = [
      for (final m in ref.watch(materialsProvider).value ?? <PaiMaterial>[])
        if (m.grade == grade && m.section == section) m,
    ];
    final tiles = [
      for (final material in online)
        FeatureTile(
          title: material.title,
          subtitle: material.summary,
          icon: material.fileParts > 0
              ? Icons.picture_as_pdf_outlined
              : Icons.open_in_new,
          onTap: () => _open(context, ref, material),
        ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text('${section.label} Kelas $grade')),
      body: SafeArea(
        child: tiles.isEmpty
            ? const Center(child: Text('Belum tersedia'))
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: tiles.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                itemBuilder: (_, index) => tiles[index],
              ),
      ),
    );
  }
}
