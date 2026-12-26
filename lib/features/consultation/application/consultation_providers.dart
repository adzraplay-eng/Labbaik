import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backend/account_cloud.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../domain/consultation.dart';

String? _uid(Ref ref) =>
    ref.watch(authStateProvider.select((s) => s.value?.id));

/// The signed-in user's questions, newest first. Empty for a guest.
final consultationsProvider = Provider<AsyncValue<List<Consultation>>>(
  (ref) => ref.watch(consultationsOfProvider(_uid(ref))),
);

/// One stream per account: a single stream would keep showing the last user's
/// list while the next one's loads. To retry, invalidate this one.
final consultationsOfProvider = StreamProvider.autoDispose
    .family<List<Consultation>, String?>((ref, uid) {
      final cloud = ref.watch(accountCloudProvider);
      if (cloud == null || uid == null) return Stream.value(const []);
      return cloud
          .consultations(uid)
          .map(
            (all) =>
                [...all.entries.map(Consultation.tryParse).nonNulls]
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
          );
    });

/// The follow-ups and answers of one question, oldest first.
final messagesProvider = Provider.autoDispose
    .family<AsyncValue<List<Message>>, String>(
      (ref, id) => ref.watch(messagesOfProvider((uid: _uid(ref), id: id))),
    );

/// One stream per account and question, for the same reason as the list. To
/// retry, invalidate this one.
final messagesOfProvider = StreamProvider.autoDispose
    .family<List<Message>, ({String? uid, String id})>((ref, key) {
      final (:uid, :id) = key;
      final cloud = ref.watch(accountCloudProvider);
      if (cloud == null || uid == null) return Stream.value(const []);
      return cloud
          .messages(id)
          .map(
            (all) =>
                [...all.entries.map(Message.tryParse).nonNulls]
                  ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
          );
    });

/// The public FAQ.
final faqProvider = StreamProvider<List<FaqEntry>>((ref) {
  final cloud = ref.watch(accountCloudProvider);
  if (cloud == null) return Stream.value(const []);
  return cloud.faq().map(
    (all) => [...all.entries.map(FaqEntry.tryParse).nonNulls],
  );
});
