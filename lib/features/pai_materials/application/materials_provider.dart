
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backend/account_cloud.dart';
import '../domain/pai_material.dart';

/// What the admins published, newest first, updated as they change it.
/// Empty without a database. Offline it shows the last copy the phone got.
final materialsProvider = StreamProvider<List<PaiMaterial>>((ref) {
  final cloud = ref.watch(accountCloudProvider);
  if (cloud == null) return Stream.value(const []);
  return cloud.materials().map(
    (all) =>
        [...all.values.map(PaiMaterial.tryParse).nonNulls]
          ..sort((a, b) => b.date.compareTo(a.date)),
  );
});

/// Opens a PDF in the phone's PDF app; false when there is none.
final pdfOpenerProvider =
    Provider<Future<bool> Function(String name, Uint8List bytes)>(
      (ref) => (name, bytes) async {
        try {
          return await const MethodChannel(
                'labbaik/link',
              ).invokeMethod<bool>('openPdf', {'name': name, 'bytes': bytes}) ??
              false;
        } catch (_) {
          return false;
        }
      },
    );

/// Opens a web link outside the app; false when nothing can.
final linkOpenerProvider = Provider<Future<bool> Function(String)>(
  (ref) => (url) async {
    try {
      return await const MethodChannel('labbaik/link')
              .invokeMethod<bool>('open', url) ??
          false;
    } catch (_) {
      return false;
    }
  },
);
