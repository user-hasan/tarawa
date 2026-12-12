import 'package:flutter/foundation.dart';

import '../../features/alerts/data/alert_repository.dart';
import '../../features/alerts/models/alert.dart';
import '../../features/crops/data/crop_repository.dart';
import '../../features/crops/models/crop.dart';
import '../../features/farmers/data/farmer_repository.dart';
import '../../features/farmers/models/farmer.dart';
import '../../features/farms/data/farm_repository.dart';
import '../../features/farms/models/farm.dart';
import '../../features/lab_results/data/lab_result_repository.dart';
import '../../features/lab_results/models/lab_result.dart';
import '../../features/users/data/user_repository.dart';
import '../../features/users/models/user.dart';
import '../../features/water_sources/data/water_source_repository.dart';
import '../../features/water_sources/models/water_source.dart';
import '../../features/water_tests/data/water_test_repository.dart';
import '../../features/water_tests/models/water_test.dart';

/// Single in-memory application store for the prototype (TAR-03).
///
/// The store owns one repository per entity (in-memory implementations
/// backed by `MockSeed` by default) and notifies listeners after every
/// successful mutation, so screens can rebuild through `AppScope`/
/// `ValueListenableBuilder` without owning any data themselves. A later
/// SQLite/API implementation only replaces the repositories behind the same
/// contracts; screens and this store's API stay unchanged.
///
/// Mutations are in-memory only: creating a new [AppStore] re-seeds the
/// original demo data, which is intentional for the prototype.
class AppStore extends ChangeNotifier {
  AppStore({
    FarmerRepository? farmerRepository,
    FarmRepository? farmRepository,
    CropRepository? cropRepository,
    WaterSourceRepository? waterSourceRepository,
    WaterTestRepository? waterTestRepository,
    LabResultRepository? labResultRepository,
    AlertRepository? alertRepository,
    UserRepository? userRepository,
  }) : farmers = farmerRepository ?? InMemoryFarmerRepository(),
       farms = farmRepository ?? InMemoryFarmRepository(),
       crops = cropRepository ?? InMemoryCropRepository(),
       waterSources = waterSourceRepository ?? InMemoryWaterSourceRepository(),
       waterTests = waterTestRepository ?? InMemoryWaterTestRepository(),
       labResults = labResultRepository ?? InMemoryLabResultRepository(),
       alerts = alertRepository ?? InMemoryAlertRepository(),
       users = userRepository ?? InMemoryUserRepository();

  final FarmerRepository farmers;
  final FarmRepository farms;
  final CropRepository crops;
  final WaterSourceRepository waterSources;
  final WaterTestRepository waterTests;
  final LabResultRepository labResults;
  final AlertRepository alerts;
  final UserRepository users;

  // --- Farmers -------------------------------------------------------------

  List<Farmer> get farmerList => farmers.getAll();

  Future<void> addFarmer(Farmer farmer) async {
    await farmers.add(farmer);
    notifyListeners();
  }

  Future<void> updateFarmer(Farmer farmer) async {
    await farmers.update(farmer);
    notifyListeners();
  }

  Future<void> deleteFarmer(String id) async {
    await farmers.delete(id);
    notifyListeners();
  }

  // --- Farms ---------------------------------------------------------------

  List<Farm> get farmList => farms.getAll();

  Future<void> addFarm(Farm farm) async {
    await farms.add(farm);
    notifyListeners();
  }

  Future<void> updateFarm(Farm farm) async {
    await farms.update(farm);
    notifyListeners();
  }

  Future<void> deleteFarm(String id) async {
    await farms.delete(id);
    notifyListeners();
  }

  // --- Crops ---------------------------------------------------------------

  List<Crop> get cropList => crops.getAll();

  Future<void> addCrop(Crop crop) async {
    await crops.add(crop);
    notifyListeners();
  }

  Future<void> updateCrop(Crop crop) async {
    await crops.update(crop);
    notifyListeners();
  }

  Future<void> deleteCrop(String id) async {
    await crops.delete(id);
    notifyListeners();
  }

  // --- Water sources ---------------------------------------------------------

  List<WaterSource> get waterSourceList => waterSources.getAll();

  Future<void> addWaterSource(WaterSource source) async {
    await waterSources.add(source);
    notifyListeners();
  }

  Future<void> updateWaterSource(WaterSource source) async {
    await waterSources.update(source);
    notifyListeners();
  }

  Future<void> deleteWaterSource(String id) async {
    await waterSources.delete(id);
    notifyListeners();
  }

  // --- Water tests -----------------------------------------------------------

  List<WaterTest> get waterTestList => waterTests.getAll();

  Future<void> addWaterTest(WaterTest test) async {
    await waterTests.add(test);
    notifyListeners();
  }

  Future<void> updateWaterTest(WaterTest test) async {
    await waterTests.update(test);
    notifyListeners();
  }

  Future<void> deleteWaterTest(String id) async {
    await waterTests.delete(id);
    notifyListeners();
  }

  // --- Lab results -------------------------------------------------------------

  List<LabResult> get labResultList => labResults.getAll();

  Future<void> addLabResult(LabResult result) async {
    await labResults.add(result);
    notifyListeners();
  }

  Future<void> updateLabResult(LabResult result) async {
    await labResults.update(result);
    notifyListeners();
  }

  Future<void> deleteLabResult(String id) async {
    await labResults.delete(id);
    notifyListeners();
  }

  // --- Alerts ------------------------------------------------------------------

  List<Alert> get alertList => alerts.getAll();

  Future<void> addAlert(Alert alert) async {
    await alerts.add(alert);
    notifyListeners();
  }

  Future<void> updateAlert(Alert alert) async {
    await alerts.update(alert);
    notifyListeners();
  }

  Future<void> deleteAlert(String id) async {
    await alerts.delete(id);
    notifyListeners();
  }

  // --- Users -------------------------------------------------------------------

  List<User> get userList => users.getAll();

  Future<void> addUser(User user) async {
    await users.add(user);
    notifyListeners();
  }

  Future<void> updateUser(User user) async {
    await users.update(user);
    notifyListeners();
  }

  Future<void> deleteUser(String id) async {
    await users.delete(id);
    notifyListeners();
  }
}
