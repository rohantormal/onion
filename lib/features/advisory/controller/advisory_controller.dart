import 'package:get/get.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

class AdvisoryController extends GetxController {
  String selectedCropStage = "Vegetative Stage (Day 30-60)";
  int selectedStageIndex = 1;
  bool isLoading = false;
  bool isLoadingTips = false;
  final Map<int, List<Map<String, String>>> _liveStageFertilizers = {};
  List<Map<String, String>> liveCropTips = [];
  String? cropTipsLang;

  @override
  void onInit() {
    super.onInit();
    fetchFertilizerGuide();
    fetchCropTips(AppStateService.to().currentLanguage);
  }

  Future<void> fetchCropTips(String langCode) async {
    if (!getIt.isRegistered<NetworkService>()) return;
    isLoadingTips = true;
    cropTipsLang = langCode;
    try {
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.cropTips,
        queryParameters: {
          'language': AppStateService.toBackendLanguage(langCode),
          'page': 1,
          'limit': 30,
        },
        unauthorizedFallback: true,
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        final items = resp['data']['items'] as List;
        liveCropTips = items.whereType<Map>().map((raw) {
          return {
            'id': raw['id']?.toString() ?? '',
            'title': raw['title']?.toString() ?? '',
            'desc': raw['description']?.toString() ?? '',
            'category': raw['category']?.toString() ?? '',
            'source': raw['source_reference']?.toString() ?? '',
          };
        }).where((t) => (t['title'] ?? '').isNotEmpty).toList();
      }
    } catch (_) {
    } finally {
      isLoadingTips = false;
      update();
    }
  }

  Future<Map<String, dynamic>?> fetchPersonalizedFertilizerAdvice({
    String? cropStage,
    String? farmId,
  }) async {
    if (!AppStateService.to().hasValidSession || !getIt.isRegistered<NetworkService>()) {
      return null;
    }
    try {
      final params = <String, dynamic>{};
      if (cropStage != null && cropStage.isNotEmpty) params['crop_stage'] = cropStage;
      if (farmId != null && farmId.isNotEmpty) params['farm_id'] = farmId;
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.fertilizerRecommendations,
        queryParameters: params,
      );
      if (resp is Map<String, dynamic>) return resp['data'] as Map<String, dynamic>?;
    } catch (_) {}
    return null;
  }

  Future<void> fetchFertilizerGuide() async {
    if (!getIt.isRegistered<NetworkService>()) return;
    isLoading = true;
    try {
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.fertilizers,
        queryParameters: {'page': 1, 'limit': 25},
        unauthorizedFallback: true,
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        final items = resp['data']['items'] as List;
        _liveStageFertilizers.clear();
        for (final raw in items.whereType<Map>()) {
          final stage = (raw['crop_stage']?.toString() ?? '').toLowerCase();
          int stageIdx = 1;
          if (stage.contains('nursery')) {
            stageIdx = 0;
          } else if (stage.contains('bulb') || stage.contains('initiation')) {
            stageIdx = 2;
          } else if (stage.contains('maturity') || stage.contains('harvest')) {
            stageIdx = 3;
          }
          final dosage = raw['dosage']?.toString() ?? '';
          final unit = raw['dosage_unit']?.toString() ?? '';
          _liveStageFertilizers.putIfAbsent(stageIdx, () => []).add({
            'name': raw['name']?.toString() ?? '',
            'dose': '$dosage $unit'.trim(),
            'timing': raw['application_method']?.toString() ?? '',
          });
        }
      }
    } catch (_) {
    } finally {
      isLoading = false;
      update();
    }
  }

  final List<String> cropStages = [
    "Nursery Stage (Day 0-30)",
    "Vegetative Stage (Day 30-60)",
    "Bulb Formation (Day 60-90)",
    "Bulb Maturity (Day 90-120)",
  ];

  final Map<int, List<Map<String, String>>> stageFertilizers = {
    0: [
      {"name": "DAP", "dose": "25 kg / acre", "timing": "Basal application in nursery"},
      {"name": "Carbofuran 3G", "dose": "5 kg / acre", "timing": "Soil application before sowing"},
    ],
    1: [
      {"name": "Urea", "dose": "25 kg / acre", "timing": "30 days after transplanting"},
      {"name": "DAP", "dose": "50 kg / acre", "timing": "Split dose with irrigation"},
      {"name": "Muriate of Potash (MOP)", "dose": "25 kg / acre", "timing": "At bulb initiation"},
      {"name": "Elemental Sulphur", "dose": "10 kg / acre", "timing": "For bulb pungency & fungal defense"},
    ],
    2: [
      {"name": "13:00:45 (Potassium Nitrate)", "dose": "5 g / L water", "timing": "Foliar spray at 65-75 days"},
      {"name": "Micronutrient Mix (Grade II)", "dose": "2.5 g / L water", "timing": "Corrects zinc & boron deficiency"},
    ],
    3: [
      {"name": "00:00:50 (Potassium Sulphate)", "dose": "5 g / L water", "timing": "15 days before harvest"},
    ],
  };

  void selectStage(int index) {
    selectedStageIndex = index;
    selectedCropStage = cropStages[index];
    update();
  }

  String getCropStageName(int index, String lang) {
    if (lang == 'mr') {
      const mrStages = [
        "रोपवाटिका अवस्था (दिवस ०-३०)",
        "शाकीय वाढीची अवस्था (दिवस ३०-६०)",
        "कांदा पोसण्याची अवस्था (दिवस ६०-९०)",
        "कांदा पक्वता अवस्था (दिवस ९०-१२०)",
      ];
      if (index >= 0 && index < mrStages.length) return mrStages[index];
    } else if (lang == 'hi') {
      const hiStages = [
        "नर्सरी अवस्था (दिन 0-30)",
        "वानस्पतिक वृद्धि अवस्था (दिन 30-60)",
        "कंद बनने की अवस्था (दिन 60-90)",
        "कंद परिपक्वता अवस्था (दिन 90-120)",
      ];
      if (index >= 0 && index < hiStages.length) return hiStages[index];
    }
    if (index >= 0 && index < cropStages.length) return cropStages[index];
    return "";
  }

  List<Map<String, String>> getStageFertilizers(int stageIndex, String lang) {
    if (lang == 'mr') {
      final mrFertilizers = {
        0: [
          {"name": "डीएपी (DAP)", "dose": "२५ किलो / एकर", "timing": "रोपवाटिकेत पेरणीपूर्वी जमिनीवर टाका"},
          {"name": "कार्बोफ्युरॉन ३जी", "dose": "५ किलो / एकर", "timing": "बियाणे पेरणीपूर्वी जमिनीत मिसळा"},
        ],
        1: [
          {"name": "युरिया (Urea)", "dose": "२५ किलो / एकर", "timing": "पुनर्लागवडीनंतर ३० दिवसांनी"},
          {"name": "डीएपी (DAP)", "dose": "५० किलो / एकर", "timing": "पाणी देताना दुसरा हप्ता द्या"},
          {"name": "पोटॅश (MOP)", "dose": "२५ किलो / एकर", "timing": "कांदा वाढ सुरू होताना"},
          {"name": "सल्फर (गंधक)", "dose": "१० किलो / एकर", "timing": "कांद्याचा तिखटपणा आणि रोगप्रतिकारशक्तीसाठी"},
        ],
        2: [
          {"name": "१३:००:४५ (पोटॅशियम नायट्रेट)", "dose": "५ ग्रॅम / लि. पाणी", "timing": "६५-७५ दिवसांनी पानांवर फवारणी"},
          {"name": "सूक्ष्म अन्नद्रव्य ग्रेड २", "dose": "२.५ ग्रॅम / लि. पाणी", "timing": "झिंक आणि बोरॉनची कमतरता दूर करण्यासाठी"},
        ],
        3: [
          {"name": "००:००:५० (पोटॅशियम सल्फेट)", "dose": "५ ग्रॅम / लि. पाणी", "timing": "काढणीपूर्वी १५ दिवस फवारणी"},
        ],
      };
      return mrFertilizers[stageIndex] ?? [];
    } else if (lang == 'hi') {
      final hiFertilizers = {
        0: [
          {"name": "डीएपी (DAP)", "dose": "25 किग्रा / एकड़", "timing": "नर्सरी में बुवाई से पहले डालें"},
          {"name": "कार्बोफ्यूरॉन 3जी", "dose": "5 किग्रा / एकड़", "timing": "बीज बुवाई से पहले मिट्टी में मिलाएं"},
        ],
        1: [
          {"name": "यूरिया (Urea)", "dose": "25 किग्रा / एकड़", "timing": "रोपाई के 30 दिन बाद"},
          {"name": "डीएपी (DAP)", "dose": "50 किग्रा / एकड़", "timing": "सिंचाई के साथ दूसरी खुराक दें"},
          {"name": "पोटाश (MOP)", "dose": "25 किग्रा / एकड़", "timing": "कंद विकास शुरू होने पर"},
          {"name": "सल्फर (गंधक)", "dose": "10 किग्रा / एकड़", "timing": "तीखापन और कवक से बचाव के लिए"},
        ],
        2: [
          {"name": "13:00:45 (पोटेशियम नाइट्रेट)", "dose": "5 ग्राम / ली. पानी", "timing": "65-75 दिनों में पर्णीय छिड़काव"},
          {"name": "सूक्ष्म पोषक तत्व ग्रेड 2", "dose": "2.5 ग्राम / ली. पानी", "timing": "जिंक और बोरॉन की कमी दूर करने हेतु"},
        ],
        3: [
          {"name": "00:00:50 (पोटेशियम सल्फेट)", "dose": "5 ग्राम / ली. पानी", "timing": "कटाई से 15 दिन पहले छिड़काव"},
        ],
      };
      return hiFertilizers[stageIndex] ?? [];
    }
    if (_liveStageFertilizers[stageIndex]?.isNotEmpty ?? false) {
      return _liveStageFertilizers[stageIndex]!;
    }
    return stageFertilizers[stageIndex] ?? [];
  }
}
