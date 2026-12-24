/// The order in which one item a day is shown: the first item, then a shuffle
/// of the rest, as positions 0 to [count] - 1.
///
/// The same on every phone, so it is made with our own numbers, not Dart's
/// Random, whose sequence may change between versions.
List<int> dailyOrder(int count) {
  final order = List.generate(count, (i) => i);
  // Park-Miller generator. Changing the seed changes every day's item.
  var seed = 20261225;
  for (var i = count - 1; i > 1; i--) {
    seed = seed * 48271 % 2147483647;
    final j = 1 + seed % i;
    final kept = order[i];
    order[i] = order[j];
    order[j] = kept;
  }
  return order;
}

/// The first day of the daily content.
final _firstDay = DateTime.utc(2026, 12, 25);

/// The item of [day] in [order]; after the last one the order starts over.
T itemForDay<T>(List<T> order, DateTime day) {
  final date = DateTime.utc(day.year, day.month, day.day);
  return order[date.difference(_firstDay).inDays % order.length];
}
