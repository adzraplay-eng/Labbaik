import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/prayer_provider.dart';
import '../domain/prayer.dart';
import 'prayer_text.dart';

/// Searchable list of kabupaten and kota. Returns the chosen [CityEntry].
Future<CityEntry?> showCitySheet(BuildContext context) =>
    showModalBottomSheet<CityEntry>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => const _CitySheet(),
    );

class _CitySheet extends ConsumerStatefulWidget {
  const _CitySheet();

  @override
  ConsumerState<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends ConsumerState<_CitySheet> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final cities = ref.watch(cityListProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Cari kabupaten atau kota',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: cities.when(
                loading: () => const LoadingView(),
                error: (_, _) =>
                    const ErrorView(message: 'Daftar kota tidak terbaca.'),
                data: (all) {
                  final wanted = _query.trim().toUpperCase();
                  final found = wanted.isEmpty
                      ? all
                      : all.where((c) => c.name.contains(wanted)).toList();
                  if (found.isEmpty) {
                    return const EmptyView(title: 'Kota tidak ditemukan');
                  }
                  return ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (context, i) => ListTile(
                      title: Text(cityTitle(found[i].name)),
                      subtitle: Text(cityTitle(found[i].province)),
                      onTap: () => Navigator.pop(context, found[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
