import 'dart:typed_data';
import 'package:get/get.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

class AnalyticsController extends GetxController {
  final NetworkService _network = getIt<NetworkService>();

  Map<String, dynamic>? dashboardAnalytics;
  Map<String, dynamic>? diseaseStats;
  Map<String, dynamic>? healthDistribution;
  Map<String, dynamic>? confidenceAnalytics;
  List<Map<String, dynamic>> scanReports = [];
  List<Map<String, dynamic>> recommendationHistory = [];

  bool isLoading = false;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    if (AppStateService.to().hasValidSession) {
      fetchAll();
    }
  }

  Future<void> fetchAll() async {
    if (!AppStateService.to().hasValidSession) return;
    isLoading = true;
    errorMessage = null;
    update();

    await Future.wait([
      _fetchSafe(EndPoint.analyticsDashboard, (d) => dashboardAnalytics = d),
      _fetchSafe(EndPoint.analyticsDiseases, (d) => diseaseStats = d),
      _fetchSafe(
        '${EndPoint.apiPrefix}/analytics/health-distribution',
        (d) => healthDistribution = d,
      ),
      _fetchSafe(
        '${EndPoint.apiPrefix}/analytics/confidence',
        (d) => confidenceAnalytics = d,
      ),
    ]);

    try {
      final scanResp = await _network.getRequest(
        '${EndPoint.apiPrefix}/reports/scans',
        queryParameters: {'page': 1, 'limit': 20},
      );
      if (scanResp is Map && scanResp['data'] is Map && scanResp['data']['items'] is List) {
        scanReports = (scanResp['data']['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}

    try {
      final recResp = await _network.getRequest(
        EndPoint.recommendationHistory,
        queryParameters: {'page': 1, 'limit': 20},
      );
      if (recResp is Map && recResp['data'] is Map && recResp['data']['items'] is List) {
        recommendationHistory = (recResp['data']['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}

    isLoading = false;
    update();
  }

  Future<void> _fetchSafe(
    String endpoint,
    void Function(Map<String, dynamic>) assign,
  ) async {
    try {
      final resp = await _network.getRequest(endpoint);
      if (resp is Map && resp['data'] is Map) {
        assign(Map<String, dynamic>.from(resp['data'] as Map));
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
    }
  }

  Future<Uint8List?> downloadScanPdf(String scanId) async {
    try {
      return await _network.getBytesRequest(EndPoint.scanReportPdf(scanId));
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
      return null;
    }
  }

  Future<Uint8List?> downloadSummaryPdf() async {
    try {
      return await _network.getBytesRequest(EndPoint.summaryReportPdf);
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
      return null;
    }
  }
}
