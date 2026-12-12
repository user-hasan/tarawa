/// Shared data layer barrel (TAR-03).
///
/// Import this file to reach the domain models, repository contracts and
/// in-memory implementations, the single mock seed, and the app store/scope
/// without depending on feature-internal paths.
library;

export '../features/alerts/data/alert_repository.dart';
export '../features/alerts/models/alert.dart';
export '../features/crops/data/crop_repository.dart';
export '../features/crops/models/crop.dart';
export '../features/farmers/data/farmer_repository.dart';
export '../features/farmers/models/farmer.dart';
export '../features/farms/data/farm_repository.dart';
export '../features/farms/models/farm.dart';
export '../features/lab_results/data/lab_result_repository.dart';
export '../features/lab_results/models/lab_result.dart';
export '../features/users/data/user_repository.dart';
export '../features/users/models/user.dart';
export '../features/water_sources/data/water_source_repository.dart';
export '../features/water_sources/models/water_source.dart';
export '../features/water_tests/data/water_test_repository.dart';
export '../features/water_tests/models/water_test.dart';
export 'mock_data/mock_seed.dart';
export 'state/app_scope.dart';
export 'state/app_store.dart';
