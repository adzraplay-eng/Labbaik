import '../../../core/services/backend/account_cloud.dart';

/// Where a question stands, named as in the database.
enum ConsultationStatus {
  waiting('Menunggu Jawaban'),
  consulting('Sedang Dikonsultasikan'),
  answered('Telah Dijawab');

  const ConsultationStatus(this.label);

  final String label;
}

/// The database rules accept these and no others.
const consultationCategories = <String>[
  'Akidah dan Keimanan',
  'Fikih dan Tata Cara Ibadah',
  'Akhlak dan Adab dalam Kehidupan',
  'Muamalah dan Hubungan Sosial',
  'Permasalahan Kehidupan Sehari-hari',
  'Keluarga dan Hubungan Antarmanusia',
];

String _optional(Object? value) => value is String ? value : '';

/// One question and where it stands.
class Consultation {
  const Consultation({
    required this.id,
    required this.category,
    required this.question,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String category;
  final String question;
  final ConsultationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// null for an entry that is incomplete or has an unknown category or status.
  static Consultation? tryParse(MapEntry<String, Day> entry) {
    final data = entry.value;
    final status = ConsultationStatus.values.asNameMap()[data['status']];
    if (status == null || !consultationCategories.contains(data['category'])) {
      return null;
    }
    if (data case {
      'category': final String category,
      'question': final String question,
      'createdAt': final DateTime createdAt,
      'updatedAt': final DateTime updatedAt,
    }) {
      return Consultation(
        id: entry.key,
        category: category,
        question: question,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    }
    return null;
  }
}

/// A follow-up from the asker, or an answer from the Rohis team.
class Message {
  const Message({
    required this.id,
    required this.fromStaff,
    required this.text,
    required this.createdAt,
    this.reference = '',
  });

  final String id;
  final bool fromStaff;
  final String text;
  final String reference;
  final DateTime createdAt;

  static Message? tryParse(MapEntry<String, Day> entry) {
    if (entry.value
        case {
          'from': final String from,
          'text': final String text,
          'createdAt': final DateTime createdAt,
        }
        when from == 'user' || from == 'staff') {
      return Message(
        id: entry.key,
        fromStaff: from == 'staff',
        text: text,
        reference: _optional(entry.value['reference']),
        createdAt: createdAt,
      );
    }
    return null;
  }
}

/// One reviewed entry of the public FAQ.
class FaqEntry {
  const FaqEntry({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    this.reference = '',
    this.explanation = '',
  });

  final String id;
  final String category;
  final String question;
  final String answer;
  final String reference;
  final String explanation;

  static FaqEntry? tryParse(MapEntry<String, Day> entry) {
    if (!consultationCategories.contains(entry.value['category'])) return null;
    if (entry.value case {
      'category': final String category,
      'question': final String question,
      'answer': final String answer,
    }) {
      return FaqEntry(
        id: entry.key,
        category: category,
        question: question,
        answer: answer,
        reference: _optional(entry.value['reference']),
        explanation: _optional(entry.value['explanation']),
      );
    }
    return null;
  }
}
