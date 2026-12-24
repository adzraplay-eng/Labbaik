/// One worship guide (CLAUDE.md feature 5).
class Guide {
  const Guide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.sections,
    required this.sources,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<GuideSection> sections;
  final List<String> sources;
}

class GuideSection {
  const GuideSection({required this.title, required this.items});

  final String title;
  final List<GuideItem> items;
}

/// A step or a point. [arabic] comes with its Latin and meaning.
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
