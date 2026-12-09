import 'package:get/get.dart';

import '../../../utils/constants/app_images.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

/// Prevalent onion disease model for UI representation.
class OnionDiseaseItem {
  final String id;
  final String nameEn;
  final String nameMr;
  final String nameHi;
  final String scientificName;
  final String severity; // High, Medium, Low
  final String imagePath;
  final String treatmentSummaryEn;
  final String treatmentSummaryMr;
  final String treatmentSummaryHi;

  const OnionDiseaseItem({
    required this.id,
    required this.nameEn,
    required this.nameMr,
    required this.nameHi,
    required this.scientificName,
    required this.severity,
    required this.imagePath,
    required this.treatmentSummaryEn,
    required this.treatmentSummaryMr,
    required this.treatmentSummaryHi,
  });
}

/// Mandi market rate model.
class MandiRateItem {
  final String marketNameEn;
  final String marketNameMr;
  final String marketNameHi;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;
  final double changePercentage; // positive = up, negative = down

  const MandiRateItem({
    required this.marketNameEn,
    required this.marketNameMr,
    required this.marketNameHi,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.changePercentage,
  });
}

class RecentScanSummary {
  final String scanId;
  final String diseaseName;
  final String status;
  final String predictionStatus;
  final int confidencePercent;
  final String createdAt;

  const RecentScanSummary({
    required this.scanId,
    required this.diseaseName,
    required this.status,
    required this.predictionStatus,
    required this.confidencePercent,
    required this.createdAt,
  });

  bool get isHealthy => diseaseName.toLowerCase().contains('healthy');
}

/// Controller for OnionCare AI Home screen.
/// Uses GetBuilder and update() consistently.
class HomeController extends GetxController {
  String get currentLanguage => AppStateService.to().currentLanguage;

  int _selectedCategoryIndex = 0;
  int get selectedCategoryIndex => _selectedCategoryIndex;

  int _selectedCropStage = 1;
  int get selectedCropStage => _selectedCropStage;

  bool _isAnalyzingLeaf = false;
  bool get isAnalyzingLeaf => _isAnalyzingLeaf;

  String? _detectedDiseaseResult;
  String? get detectedDiseaseResult => _detectedDiseaseResult;

  bool isLoadingDashboard = false;
  Map<String, dynamic> statistics = {
    'total_farms': 0,
    'total_scans': 0,
    'healthy_scans': 0,
    'disease_detected': 0,
  };
  List<RecentScanSummary> recentScans = [];

  @override
  void onInit() {
    super.onInit();
    if (AppStateService.to().hasValidSession) {
      fetchDashboard();
    }
  }

  Future<void> fetchDashboard() async {
    if (!AppStateService.to().hasValidSession || !getIt.isRegistered<NetworkService>()) {
      return;
    }
    isLoadingDashboard = true;
    try {
      final resp = await getIt<NetworkService>().getRequest(EndPoint.dashboard);
      if (resp is Map && resp['data'] is Map) {
        final data = resp['data'] as Map;
        if (data['statistics'] is Map) {
          statistics = Map<String, dynamic>.from(data['statistics'] as Map);
        }
        final rawScans = data['recent_scans'];
        if (rawScans is List) {
          recentScans = rawScans.whereType<Map>().map((item) {
            final confRaw = item['confidence_score'];
            final confPct = confRaw is num ? (confRaw.toDouble() * 100).round() : 0;
            return RecentScanSummary(
              scanId: item['scan_id']?.toString() ?? '',
              diseaseName: item['disease_name']?.toString() ?? 'Unknown',
              status: item['status']?.toString() ?? '',
              predictionStatus: item['prediction_status']?.toString() ?? '',
              confidencePercent: confPct,
              createdAt: item['created_at']?.toString() ?? '',
            );
          }).toList();
        }
      }
    } catch (_) {
    } finally {
      isLoadingDashboard = false;
      update(['recent_scans', 'home_header']);
      update();
    }
  }

  final List<OnionDiseaseItem> prevalentDiseases = const [
    OnionDiseaseItem(
      id: "purple_blotch",
      nameEn: "Purple Blotch",
      nameMr: "जांभळा करपा",
      nameHi: "बैंगनी धब्बा",
      scientificName: "Alternaria porri",
      severity: "High",
      imagePath: AppImages.purpleBlotch,
      treatmentSummaryEn: "Spray Difenoconazole or Mancozeb 2.5g/L water.",
      treatmentSummaryMr: "डायफेनोकोनाझोल किंवा मँकोझेब २.५ ग्रॅम/लिटर फवारा.",
      treatmentSummaryHi: "डिफेनोकोनाज़ोल या मैंकोज़ेब 2.5 ग्राम/लीटर छिड़कें।",
    ),
    OnionDiseaseItem(
      id: "stemphylium_blight",
      nameEn: "Stemphylium Blight",
      nameMr: "स्टेमफिलियम करपा",
      nameHi: "स्टेमफिलियम झुलसा",
      scientificName: "Stemphylium vesicarium",
      severity: "High",
      imagePath: AppImages.stemphyliumBlight,
      treatmentSummaryEn: "Spray Propiconazole or Tebuconazole @ 1ml/L.",
      treatmentSummaryMr: "टिल्ट (प्रोपिकोनाझोल) १ मिली/लिटर पाण्यात फवारा.",
      treatmentSummaryHi: "टिल्ट (प्रोपिकोनाज़ोल) 1 मिली/लीटर पानी में छिड़कें।",
    ),
    OnionDiseaseItem(
      id: "downy_mildew",
      nameEn: "Downy Mildew",
      nameMr: "केवडा / डाऊनी मिल्ड्यू",
      nameHi: "डाउनी मिल्ड्यू",
      scientificName: "Peronospora destructor",
      severity: "Medium",
      imagePath: AppImages.downyMildew,
      treatmentSummaryEn: "Spray Metalaxyl-M + Mancozeb 2.5g/L water.",
      treatmentSummaryMr: "रिडोमिल गोल्ड २.५ ग्रॅम/लिटर पाण्यात फवारा.",
      treatmentSummaryHi: "रिडोमिल गोल्ड 2.5 ग्राम/लीटर पानी में छिड़कें।",
    ),
    OnionDiseaseItem(
      id: "botrytis_blight",
      nameEn: "Botrytis Blight",
      nameMr: "बोट्रायटिस करपा",
      nameHi: "बोट्राइटिस झुलसा",
      scientificName: "Botrytis squamosa",
      severity: "High",
      imagePath: AppImages.basalRot,
      treatmentSummaryEn: "Spray Carbendazim + Mancozeb @ 2g/L water.",
      treatmentSummaryMr: "कार्बेन्डाझिम + मँकोझेब २ ग्रॅम/लिटर फवारा.",
      treatmentSummaryHi: "कार्बेन्डाज़िम + मैंकोज़ेब 2 ग्राम/लीटर छिड़कें।",
    ),
    OnionDiseaseItem(
      id: "onion_thrips",
      nameEn: "Onion Thrips",
      nameMr: "कांद्यावरील थ्रिप्स (बोकड्या)",
      nameHi: "प्याज का थ्रिप्स",
      scientificName: "Thrips tabaci",
      severity: "High",
      imagePath: AppImages.onionThrips,
      treatmentSummaryEn: "Spray Fipronil 5% SC @ 1.5ml/L with sticker.",
      treatmentSummaryMr: "फिप्रोनिल १.५ मिली/लिटर पाण्यात स्टिकरसह फवारा.",
      treatmentSummaryHi: "फिप्रोनिल 1.5 मिली/लीटर पानी में स्टीकर के साथ छिड़कें।",
    ),
  ];

  List<MandiRateItem> mandiRates = [
    const MandiRateItem(
      marketNameEn: "Lasalgaon Mandi",
      marketNameMr: "लासलगाव बाजार समिती",
      marketNameHi: "लासलगांव मंडी",
      minPrice: 2200.0,
      maxPrice: 3850.0,
      modalPrice: 3250.0,
      changePercentage: 8.2,
    ),
    const MandiRateItem(
      marketNameEn: "Nashik APMC",
      marketNameMr: "नाशिक कृषी उत्पन्न बाजार",
      marketNameHi: "नासिक एपीएमसी",
      minPrice: 2000.0,
      maxPrice: 3500.0,
      modalPrice: 2950.0,
      changePercentage: 4.8,
    ),
    const MandiRateItem(
      marketNameEn: "Pimpalgaon Baswant",
      marketNameMr: "पिंपळगाव बसवंत बाजार",
      marketNameHi: "पिंपलगांव मंडी",
      minPrice: 2150.0,
      maxPrice: 3600.0,
      modalPrice: 3100.0,
      changePercentage: -2.1,
    ),
    const MandiRateItem(
      marketNameEn: "Pune APMC",
      marketNameMr: "पुणे बाजार समिती (गुलटेकडी)",
      marketNameHi: "पुणे मंडी",
      minPrice: 1900.0,
      maxPrice: 3000.0,
      modalPrice: 2500.0,
      changePercentage: 3.5,
    ),
  ];

  void changeLanguage(String langCode) {
    AppStateService.to().changeLanguage(langCode);
    update([
      'home_header',
      'disease_scanner',
      'recent_scans',
      'weather_spray',
      'quick_actions',
      'prevalent_diseases',
      'mandi_rates',
      'crop_timeline',
    ]);
    update();
  }

  void selectCategory(int index) {
    _selectedCategoryIndex = index;
    update(['quick_actions']);
  }

  void selectCropStage(int index) {
    _selectedCropStage = index;
    update(['crop_timeline']);
  }

  Future<void> triggerScan() async {
    await fetchDashboard();
    if (recentScans.isNotEmpty) {
      final latest = recentScans.first;
      _detectedDiseaseResult =
          "${latest.diseaseName} (${latest.confidencePercent}% Confidence)";
      update(['disease_scanner']);
    }
  }

  void resetScan() {
    _detectedDiseaseResult = null;
    _isAnalyzingLeaf = false;
    update(['disease_scanner']);
  }
}
