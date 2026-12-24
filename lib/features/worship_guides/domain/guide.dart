/// One worship guide (CLAUDE.md feature 5).
class Guide {
  const Guide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<GuideSection> sections;
}

class GuideSection {
  const GuideSection({required this.title, required this.items});

  final String title;
  final List<GuideItem> items;
}

/// A step or a point. Arabic, Latin and meaning are shown when given.
class GuideItem {
  const GuideItem({
    required this.title,
    this.text = '',
    this.arabic,
    this.latin,
    this.meaning,
    this.source,
  });

  final String title;
  final String text;
  final String? arabic;
  final String? latin;
  final String? meaning;
  final String? source;
}
