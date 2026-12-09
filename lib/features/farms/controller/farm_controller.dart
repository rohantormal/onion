import 'package:get/get.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

class FarmItemModel {
  final String id;
  final String farmName;
  final String location;
  final double area;
  final String areaUnit;
  final String? soilType;
  final String? irrigationType;

  const FarmItemModel({
    required this.id,
    required this.farmName,
    required this.location,
    required this.area,
    required this.areaUnit,
    this.soilType,
    this.irrigationType,
  });

  factory FarmItemModel.fromJson(Map<String, dynamic> json) {
    return FarmItemModel(
      id: json['id']?.toString() ?? '',
      farmName: json['farm_name']?.toString() ?? 'Onion Farm',
      location: json['location']?.toString() ?? '',
      area: (json['area'] as num?)?.toDouble() ?? 1.0,
      areaUnit: json['area_unit']?.toString() ?? 'acre',
      soilType: json['soil_type']?.toString(),
      irrigationType: json['irrigation_type']?.toString(),
    );
  }
}

class FarmController extends GetxController {
  final NetworkService _network = getIt<NetworkService>();

  List<FarmItemModel> farms = [];
  Map<String, Map<String, dynamic>> farmAnalytics = {};
  bool isLoading = false;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    if (AppStateService.to().hasValidSession) {
      fetchFarms();
    }
  }

  Future<void> fetchFarms() async {
    if (!AppStateService.to().hasValidSession) return;
    isLoading = true;
    errorMessage = null;
    update();

    try {
      final resp = await _network.getRequest(
        EndPoint.farms,
        queryParameters: {'page': 1, 'limit': 50},
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        farms = (resp['data']['items'] as List)
            .whereType<Map>()
            .map((e) => FarmItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (farms.isNotEmpty &&
            (AppStateService.to().primaryFarmId == null ||
                AppStateService.to().primaryFarmId!.isEmpty)) {
          await AppStateService.to().setPrimaryFarmId(farms.first.id);
        }
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<bool> createFarm({
    required String farmName,
    required String location,
    required double area,
    String areaUnit = 'acre',
    String? soilType,
    String? irrigationType,
  }) async {
    try {
      final body = <String, dynamic>{
        'farm_name': farmName.trim(),
        'location': location.trim(),
        'area': area,
        'area_unit': areaUnit,
      };
      if (soilType != null && soilType.trim().isNotEmpty) {
        body['soil_type'] = soilType.trim();
      }
      if (irrigationType != null && irrigationType.trim().isNotEmpty) {
        body['irrigation_type'] = irrigationType.trim();
      }
      final resp = await _network.postRequest(EndPoint.farms, body: body);
      if (resp is Map && resp['success'] == true) {
        await fetchFarms();
        return true;
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
    }
    return false;
  }

  Future<bool> updateFarm(
    String farmId, {
    required String farmName,
    required String location,
    required double area,
    String? soilType,
    String? irrigationType,
  }) async {
    try {
      final body = <String, dynamic>{
        'farm_name': farmName.trim(),
        'location': location.trim(),
        'area': area,
      };
      if (soilType != null && soilType.trim().isNotEmpty) {
        body['soil_type'] = soilType.trim();
      }
      if (irrigationType != null && irrigationType.trim().isNotEmpty) {
        body['irrigation_type'] = irrigationType.trim();
      }
      final resp = await _network.putRequest(EndPoint.farmById(farmId), body: body);
      if (resp is Map && resp['success'] == true) {
        await fetchFarms();
        return true;
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
    }
    return false;
  }

  Future<bool> deleteFarm(String farmId) async {
    try {
      final resp = await _network.deleteRequest(EndPoint.farmById(farmId));
      if (resp is Map && resp['success'] == true) {
        farms.removeWhere((f) => f.id == farmId);
        if (AppStateService.to().primaryFarmId == farmId) {
          await AppStateService.to().setPrimaryFarmId(farms.isNotEmpty ? farms.first.id : null);
        }
        update();
        return true;
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
    }
    return false;
  }

  Future<Map<String, dynamic>?> fetchFarmAnalytics(String farmId) async {
    try {
      final resp = await _network.getRequest('${EndPoint.apiPrefix}/analytics/farms/$farmId');
      if (resp is Map && resp['data'] is Map) {
        final data = Map<String, dynamic>.from(resp['data'] as Map);
        farmAnalytics[farmId] = data;
        update();
        return data;
      }
    } catch (_) {}
    return null;
  }
}
