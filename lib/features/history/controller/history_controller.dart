import 'package:get/get.dart';

import '../../../utils/constants/app_images.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

class HistoryScanModel {
  final String id;
  final String diseaseName;
  final String date;
  final bool isHealthy;
  final String severity;
  final String imagePath;
  final int confidencePercent;

  const HistoryScanModel({
    required this.id,
    required this.diseaseName,
    required this.date,
    required this.isHealthy,
    required this.severity,
    required this.imagePath,
    this.confidencePercent = 0,
  });
}

class HistoryController extends GetxController {
  final NetworkService _network = getIt<NetworkService>();

  List<HistoryScanModel> historyItems = [];
  bool isLoading = false;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    if (AppStateService.to().hasValidSession) {
      fetchHistory();
    }
  }

  static String _assetForDisease(String? name) {
    final lower = (name ?? '').toLowerCase();
    if (lower.contains('healthy')) return AppImages.onionFieldBanner;
    if (lower.contains('downy')) return AppImages.downyMildew;
    if (lower.contains('stemphylium')) return AppImages.stemphyliumBlight;
    if (lower.contains('botrytis')) return AppImages.basalRot;
    return AppImages.purpleBlotch;
  }

  static String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> fetchHistory() async {
    if (!AppStateService.to().hasValidSession) return;
    isLoading = true;
    errorMessage = null;
    update();

    try {
      final resp = await _network.getRequest(
        EndPoint.history,
        queryParameters: {'page': 1, 'limit': 50},
      );
      if (resp is Map && resp['data'] is Map) {
        final items = resp['data']['items'];
        if (items is List) {
          historyItems = items.whereType<Map>().map((raw) {
            final diseaseName = raw['disease_name']?.toString() ??
                (raw['prediction_status'] == 'no_leaf_detected'
                    ? 'Unclear Leaf'
                    : raw['status']?.toString() ?? 'Unknown');
            final isHealthy = diseaseName.toLowerCase().contains('healthy');
            final confRaw = raw['confidence_score'];
            final confPct = confRaw is num ? (confRaw.toDouble() * 100).round() : 0;
            return HistoryScanModel(
              id: raw['scan_id']?.toString() ?? '',
              diseaseName: diseaseName,
              date: _formatDate(raw['created_at']?.toString() ?? ''),
              isHealthy: isHealthy,
              severity: isHealthy ? 'None' : 'Detected',
              imagePath: _assetForDisease(diseaseName),
              confidencePercent: confPct,
            );
          }).toList();
        }
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> deleteHistoryItem(String scanId) async {
    if (scanId.isEmpty) return;
    try {
      await _network.deleteRequest(EndPoint.historyById(scanId));
      historyItems.removeWhere((item) => item.id == scanId);
      update();
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    final ids = historyItems.map((e) => e.id).where((id) => id.isNotEmpty).toList();
    for (final id in ids) {
      try {
        await _network.deleteRequest(EndPoint.historyById(id));
      } catch (_) {}
    }
    historyItems.clear();
    update();
  }

  Future<void> restoreSampleHistory() async {
    await fetchHistory();
  }
}
