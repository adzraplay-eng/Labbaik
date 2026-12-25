/// One slide deck, shown as page images under `assets/pai/<id>/`.
class Deck {
  const Deck({
    required this.id,
    required this.grade,
    required this.title,
    required this.pages,
  });

  final String id;
  final String grade;
  final String title;
  final int pages;

  /// [page] counts from 1.
  String slide(int page) => 'assets/pai/$id/$page.jpg';
}
