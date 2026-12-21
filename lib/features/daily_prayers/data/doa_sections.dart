import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../domain/doa.dart';
import 'doa_data.dart';

/// Ibadah > Doa Harian.
const doaSection = DoaSection(
  title: AppStrings.doaTitle,
  basePath: AppRoutes.dailyPrayers,
  categories: doaCategories,
);

/// Ibadah > Dzikir dan Tasbih. Holds dzikir pagi and petang for now; the
/// digital tasbih counter comes with Feature 7.
const dzikirSection = DoaSection(
  title: AppStrings.dzikirTitle,
  basePath: AppRoutes.dhikr,
  categories: dzikirCategories,
);
