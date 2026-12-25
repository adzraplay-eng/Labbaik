import 'package:material_ui/material_ui.dart';

/// The sections of a class page, in order.
enum PaiSection {
  materi('materi', 'Materi PAI', Icons.menu_book_outlined),
  rangkuman('rangkuman', 'Rangkuman', Icons.summarize_outlined),
  quizizz('quizizz', 'Quizizz', Icons.quiz_outlined),
  sts('sts', 'Kisi-kisi STS', Icons.checklist_outlined),
  sas('sas', 'Kisi-kisi SAS', Icons.fact_check_outlined);

  const PaiSection(this.slug, this.label, this.icon);

  /// Its part of the address.
  final String slug;
  final String label;
  final IconData icon;

  static PaiSection? bySlug(String slug) =>
      values.where((s) => s.slug == slug).firstOrNull;

  /// The section named in the dashboard. Slides are shown under Materi PAI.
  static PaiSection? byLabel(Object? label) => label == 'PowerPoint'
      ? materi
      : values.where((s) => s.label == label).firstOrNull;
}

/// One entry published from the admin dashboard.
class PaiMaterial {
  const PaiMaterial({
    required this.title,
    required this.grade,
    required this.section,
    required this.link,
    required this.date,
    this.topic = '',
    this.description = '',
  });

  final String title;
  final String grade;
  final PaiSection section;
  final String link;

  /// "yyyy-MM-dd".
  final String date;
  final String topic;
  final String description;

  String get summary => [
    if (topic.isNotEmpty) topic,
    if (description.isNotEmpty) description,
    date,
  ].join(' · ');

  /// null for an entry that is incomplete or whose link is not `https`.
  static PaiMaterial? tryParse(Map<String, dynamic> data) {
    final section = PaiSection.byLabel(data['section']);
    if (section == null) return null;
    if (data
        case {
          'title': final String title,
          'grade': final String grade,
          'link': final String link,
          'date': final String date,
        }
        when link.startsWith('https://')) {
      final topic = data['topic'], description = data['description'];
      return PaiMaterial(
        title: title,
        grade: grade,
        section: section,
        link: link,
        date: date,
        topic: topic is String ? topic : '',
        description: description is String ? description : '',
      );
    }
    return null;
  }
}
