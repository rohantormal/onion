import 'package:get/get.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

class DiseaseModel {
  final String id;
  final String nameEn;
  final String nameMr;
  final String nameHi;
  final String scientificName;
  final String severity;
  final String imagePath;
  final List<String> symptoms;
  final List<String> symptomsMr;
  final List<String> symptomsHi;
  final List<String> prevention;
  final List<String> preventionMr;
  final List<String> preventionHi;
  final String treatment;
  final String treatmentMr;
  final String treatmentHi;

  const DiseaseModel({
    required this.id,
    required this.nameEn,
    required this.nameMr,
    required this.nameHi,
    required this.scientificName,
    required this.severity,
    required this.imagePath,
    required this.symptoms,
    required this.symptomsMr,
    required this.symptomsHi,
    required this.prevention,
    required this.preventionMr,
    required this.preventionHi,
    required this.treatment,
    required this.treatmentMr,
    required this.treatmentHi,
  });

  String getLocalizedName(String lang) {
    if (lang == 'mr') return nameMr;
    if (lang == 'hi') return nameHi;
    return nameEn;
  }

  List<String> getLocalizedSymptoms(String lang) {
    if (lang == 'mr') return symptomsMr;
    if (lang == 'hi') return symptomsHi;
    return symptoms;
  }

  List<String> getLocalizedPrevention(String lang) {
    if (lang == 'mr') return preventionMr;
    if (lang == 'hi') return preventionHi;
    return prevention;
  }

  String getLocalizedTreatment(String lang) {
    if (lang == 'mr') return treatmentMr;
    if (lang == 'hi') return treatmentHi;
    return treatment;
  }

  String getName(String lang) => getLocalizedName(lang);

  String getSeverity(String lang) {
    if (lang == 'mr') {
      if (severity == 'High') return 'गंभीर';
      if (severity == 'Medium') return 'मध्यम';
      return 'कमी';
    } else if (lang == 'hi') {
      if (severity == 'High') return 'गंभीर';
      if (severity == 'Medium') return 'मध्यम';
      return 'कम';
    }
    return severity;
  }

  List<String> getSymptoms(String lang) => getLocalizedSymptoms(lang);
  List<String> getPrevention(String lang) => getLocalizedPrevention(lang);
  String getTreatment(String lang) => getLocalizedTreatment(lang);
}

class DiseaseController extends GetxController {
  String searchQuery = "";
  List<DiseaseModel> _liveDiseases = List<DiseaseModel>.from(_allDiseases);
  DiseaseModel selectedDisease = _allDiseases.first;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    fetchDiseases();
  }

  Future<void> fetchDiseases() async {
    if (!getIt.isRegistered<NetworkService>()) return;
    isLoading = true;
    try {
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.diseases,
        queryParameters: {'page': 1, 'limit': 25},
        unauthorizedFallback: true,
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        final items = resp['data']['items'] as List;
        if (items.isNotEmpty) {
          final merged = <DiseaseModel>[];
          for (final raw in items.whereType<Map>()) {
            final slug = (raw['slug']?.toString() ?? '').toLowerCase();
            final name = raw['name']?.toString() ?? '';
            if (slug == 'healthy') continue; // Healthy stays positive reference, not disease card
            final preset = _allDiseases.firstWhereOrNull(
              (d) =>
                  d.id.replaceAll('_', '-') == slug ||
                  d.nameEn.toLowerCase() == name.toLowerCase(),
            );
            merged.add(
              DiseaseModel(
                id: raw['id']?.toString() ?? (preset?.id ?? slug),
                nameEn: name.isNotEmpty ? name : (preset?.nameEn ?? slug),
                nameMr: preset?.nameMr ?? name,
                nameHi: preset?.nameHi ?? name,
                scientificName:
                    raw['scientific_name']?.toString() ?? (preset?.scientificName ?? ''),
                severity: preset?.severity ?? 'High',
                imagePath: preset?.imagePath ?? AppImages.purpleBlotch,
                symptoms: raw['symptoms'] != null && raw['symptoms'].toString().trim().isNotEmpty
                    ? [raw['symptoms'].toString()]
                    : (preset?.symptoms ?? []),
                symptomsMr: preset?.symptomsMr ??
                    (raw['symptoms'] != null ? [raw['symptoms'].toString()] : []),
                symptomsHi: preset?.symptomsHi ??
                    (raw['symptoms'] != null ? [raw['symptoms'].toString()] : []),
                prevention:
                    raw['prevention'] != null && raw['prevention'].toString().trim().isNotEmpty
                        ? [raw['prevention'].toString()]
                        : (preset?.prevention ?? []),
                preventionMr: preset?.preventionMr ??
                    (raw['prevention'] != null ? [raw['prevention'].toString()] : []),
                preventionHi: preset?.preventionHi ??
                    (raw['prevention'] != null ? [raw['prevention'].toString()] : []),
                treatment: raw['description']?.toString() ?? (preset?.treatment ?? ''),
                treatmentMr: preset?.treatmentMr ?? (raw['description']?.toString() ?? ''),
                treatmentHi: preset?.treatmentHi ?? (raw['description']?.toString() ?? ''),
              ),
            );
          }
          if (merged.isNotEmpty) {
            _liveDiseases = merged;
            selectedDisease = _liveDiseases.first;
          }
        }
      }
    } catch (_) {
    } finally {
      isLoading = false;
      update();
    }
  }

  void updateSearch(String query) => updateSearchQuery(query);

  static const List<DiseaseModel> _allDiseases = [
    DiseaseModel(
      id: "purple_blotch",
      nameEn: "Purple Blotch",
      nameMr: "जांभळा करपा",
      nameHi: "बैंगनी धब्बा",
      scientificName: "Alternaria porri",
      severity: "High",
      imagePath: AppImages.purpleBlotch,
      symptoms: [
        "Small, sunken, whitish flecks that develop a purple center",
        "Concentric rings on leaves and flower stalks",
        "Leaves turn yellow and lodge prematurely",
      ],
      symptomsMr: [
        "पानांवर लहान, खोलगट, पांढुरके डाग जे पुढे जाऊन जांभळे होतात",
        "पाने आणि फुलोऱ्याच्या दांड्यावर गोलाकार कडी (वलये) दिसणे",
        "पाने पिवळी पडून वेळेपूर्वीच खाली वाकतात व सुकतात",
      ],
      symptomsHi: [
        "पत्तियों पर छोटे, धंसे हुए, सफेद धब्बे जो आगे चलकर बैंगनी रंग के हो जाते हैं",
        "पत्तियों और फूल के डंठल पर संकेंद्रित (गोल) छल्ले बनना",
        "पत्तियां पीली पड़ जाती हैं और समय से पहले सूखकर गिर जाती हैं",
      ],
      prevention: [
        "Use certified disease-free seeds or seedlings",
        "Avoid overhead irrigation to minimize leaf wetness",
        "Crop rotation with non-allium crops for 2-3 years",
      ],
      preventionMr: [
        "प्रमाणित व निरोगी बियाणे किंवा रोपे वापरा",
        "पानांवर जास्त काळ पाणी साचू नये म्हणून ठिबक सिंचनाचा वापर करा",
        "कांद्याची इतर पिकांसोबत २-३ वर्षे फेरपालट करा",
      ],
      preventionHi: [
        "प्रमाणित रोगमुक्त बीज या पौध का उपयोग करें",
        "पत्तियों का गीलापन कम करने के लिए ड्रिप सिंचाई का उपयोग करें",
        "प्याज की फसलों का 2-3 वर्षों के लिए फसल चक्र अपनाएं",
      ],
      treatment: "Spray Azoxystrobin 11% + Difenoconazole 25% SC @ 0.5ml/L or Mancozeb @ 2.5g/L.",
      treatmentMr: "कस्टोडिया (अझॉक्सिस्ट्रॉबिन + डायफेनोकोनाझोल) ०.५ मिली/लिटर किंवा मँकोझेब २.५ ग्रॅम/लिटर पाण्यात मिसळून फवारा.",
      treatmentHi: "कस्टोडिया (एज़ोक्सीस्ट्रोबिन + डिफेनोकोनाज़ोल) 0.5 मिली/लीटर या मैंकोज़ेब 2.5 ग्राम/लीटर पानी में छिड़कें।",
    ),
    DiseaseModel(
      id: "stemphylium_blight",
      nameEn: "Stemphylium Blight",
      nameMr: "स्टेमफिलियम करपा",
      nameHi: "स्टेमफिलियम झुलसा",
      scientificName: "Stemphylium vesicarium",
      severity: "High",
      imagePath: AppImages.stemphyliumBlight,
      symptoms: [
        "Small, yellowish to orange flecks or streaks",
        "Elongated spots that coalesce into extensive blights",
        "Black powdery spore mass forms on older lesions",
      ],
      symptomsMr: [
        "पानांवर पिवळसर ते नारंगी रंगाचे लांबट चट्टे",
        "डाग एकत्र येऊन पाने मोठ्या प्रमाणावर जळाल्यासारखी दिसतात",
        "जुन्या डागांवर काळ्या रंगाची बुरशीची भुकटी तयार होते",
      ],
      symptomsHi: [
        "पत्तियों पर छोटे, पीले से नारंगी रंग के धब्बे या धारियां",
        "धब्बे आपस में मिलकर बड़े झुलसा रोग में बदल जाते हैं",
        "पुराने धब्बों पर काले रंग का फफूंद पाउडर बन जाता है",
      ],
      prevention: [
        "Maintain proper plant spacing for air circulation",
        "Destroy and burn crop residue after harvest",
        "Apply balanced nitrogen fertilizer; avoid excess urea",
      ],
      preventionMr: [
        "हवा खेळती राहण्यासाठी रोपांमध्ये योग्य अंतर ठेवा",
        "काढणीनंतर शेतातील काडीकचरा जाळून नष्ट करा",
        "संतुलित खत द्या; युरियाचा अतिरेक टाळा",
      ],
      preventionHi: [
        "हवा के संचार के लिए पौधों के बीच उचित दूरी रखें",
        "कटाई के बाद खेत के अवशेषों को नष्ट कर दें",
        "संतुलित नाइट्रोजन खाद डालें; अधिक यूरिया से बचें",
      ],
      treatment: "Spray Propiconazole 25% EC @ 1ml/L or Nativo (Tebuconazole + Trifloxystrobin) @ 0.5g/L.",
      treatmentMr: "टिल्ट (प्रोपिकोनाझोल) १ मिली/लिटर किंवा नेटिव्हो ०.५ ग्रॅम/लिटर पाण्यात मिसळून फवारणी करा.",
      treatmentHi: "टिल्ट (प्रोपिकोनाज़ोल) 1 मिली/लीटर या नेटिवो 0.5 ग्राम/लीटर पानी में छिड़कें।",
    ),
    DiseaseModel(
      id: "downy_mildew",
      nameEn: "Downy Mildew",
      nameMr: "केवडा / डाऊनी मिल्ड्यू",
      nameHi: "डाउनी मिल्ड्यू / तुलासिता",
      scientificName: "Peronospora destructor",
      severity: "Medium",
      imagePath: AppImages.downyMildew,
      symptoms: [
        "Pale, elongated patches on leaves covered with violet-gray fuzzy mold",
        "Leaves pale, bend downward, and wither from tips",
        "Stunted bulbs with spongy neck and reduced storage quality",
      ],
      symptomsMr: [
        "पानांवर फिकट रंगाचे लांबट चट्टे ज्यावर जांभळट-राखाडी बुरशी दिसते",
        "पाने फिकट पडून खाली वाकतात व टोकाकडून सुकतात",
        "कांद्याची वाढ खुंटते आणि साठवणुकीत टिकत नाही",
      ],
      symptomsHi: [
        "पत्तियों पर हल्के रंग के धब्बे जिन पर बैंगनी-धूसर फफूंद दिखाई देती है",
        "पत्तियां पीली होकर नीचे झुक जाती हैं और सिरों से सूखती हैं",
        "कंद छोटे रह जाते हैं और भंडारण में सड़ने लगते हैं",
      ],
      prevention: [
        "Avoid poorly drained and waterlogged fields",
        "Follow recommended planting dates to avoid high humidity periods",
        "Do not cultivate onions near existing allium crops",
      ],
      preventionMr: [
        "पाण्याचा निचरा न होणाऱ्या जमिनीत कांदा लागवड टाळा",
        "जास्त आर्द्रता असणाऱ्या हवामानात फवारणीचे नियोजन करा",
        "जुन्या कांदा पिकाजवळ नवीन रोपवाटिका करू नका",
      ],
      preventionHi: [
        "खराब जल निकासी वाले खेतों में प्याज न लगाएं",
        "उच्च आर्द्रता के समय उचित कीटनाशक योजना बनाएं",
        "पुरानी प्याज की फसल के पास नई पौध न लगाएं",
      ],
      treatment: "Spray Metalaxyl-M + Mancozeb (Ridomil Gold) @ 2.5g/L or Cymoxanil + Mancozeb @ 2g/L.",
      treatmentMr: "रिडोमिल गोल्ड (मेटालॅक्सिल + मँकोझेब) २.५ ग्रॅम/लिटर पाण्यात मिसळून तात्काळ फवारणी करा.",
      treatmentHi: "रिडोमिल गोल्ड (मेटालेक्सिल + मैंकोज़ेब) 2.5 ग्राम/लीटर पानी में घोलकर छिड़कें।",
    ),
    DiseaseModel(
      id: "basal_rot",
      nameEn: "Fusarium Basal Rot",
      nameMr: "कांदा मुळकुज / तळकुज",
      nameHi: "फ्यूजेरियम तना व मूल सड़न",
      scientificName: "Fusarium oxysporum f. sp. cepae",
      severity: "High",
      imagePath: AppImages.basalRot,
      symptoms: [
        "Yellowing and dying back of leaves from tip downward",
        "Roots turn pinkish or brown and decay completely",
        "Soft rotting of stem plate and bulb tissues",
      ],
      symptomsMr: [
        "पाने टोकाकडून खाली पिवळी पडून वाळतात",
        "कांद्याची मुळे गुलाबी किंवा तपकिरी होऊन पूर्ण सडतात",
        "कांद्याचा बुडखा मऊ पडून कुजतो आणि दुर्गंधी येते",
      ],
      symptomsHi: [
        "पत्तियां ऊपर से नीचे की ओर पीली पड़कर सूखती हैं",
        "जड़ें गुलाबी या भूरी होकर पूरी तरह सड़ जाती हैं",
        "कंद का निचला हिस्सा मुलायम होकर सड़ जाता है",
      ],
      prevention: [
        "Treat seedlings with Trichoderma viride @ 5g/L before transplanting",
        "Avoid root injury during weeding and hoeing",
        "Apply Trichoderma-enriched farmyard manure in soil",
      ],
      preventionMr: [
        "लागवडीपूर्वी कांदा रोपांची मुळे ट्रायकोडर्मा ५ ग्रॅम/लिटर द्रावणात बुडवून लावा",
        "खुरपणी करताना मुळांना इजा होणार नाही याची काळजी घ्या",
        "शेणखतामध्ये ट्रायकोडर्मा मिसळून जमिनीत द्या",
      ],
      preventionHi: [
        "रोपाई से पहले जड़ों को ट्राइकोडर्मा 5 ग्राम/लीटर घोल में उपचारित करें",
        "निराई-गुड़ाई के समय जड़ों को चोट न पहुंचाएं",
        "गोबर की खाद में ट्राइकोडर्मा मिलाकर मिट्टी में डालें",
      ],
      treatment: "Soil drench Carbendazim 50% WP @ 2g/L or Thiophanate Methyl @ 1.5g/L around infected root zone.",
      treatmentMr: "कार्बेन्डाझिम (बाविस्टीन) २ ग्रॅम/लिटर किंवा रोको (थायोफॅनेट मिथाईल) १.५ ग्रॅम/लिटर झाडांच्या मुळाशी ड्रेचिंग (आळवणी) करा.",
      treatmentHi: "कार्बेन्डाज़िम 2 ग्राम/लीटर या थायोफैनेट मिथाइल 1.5 ग्राम/लीटर पौधे की जड़ों के पास ड्रेंचिंग करें।",
    ),
    DiseaseModel(
      id: "onion_thrips",
      nameEn: "Onion Thrips",
      nameMr: "कांद्यावरील थ्रिप्स (पांढरी माशी / बोकड्या)",
      nameHi: "प्याज का थ्रिप्स (चूसा कीट)",
      scientificName: "Thrips tabaci",
      severity: "High",
      imagePath: AppImages.onionThrips,
      symptoms: [
        "Silver-white patches and streaks on leaves",
        "Leaves become curled, distorted, and crinkled",
        "Tips wither and dry, severely reducing bulb size",
      ],
      symptomsMr: [
        "पानांवर चंदेरी-पांढरे डाग आणि लांबट पट्टे दिसणे",
        "पाने वाकडी-तिकडी होऊन गोळा होतात (बोकड्या रोग)",
        "पानांची टोके वाळतात आणि कांद्याचा आकार खूप लहान राहतो",
      ],
      symptomsHi: [
        "पत्तियों पर चांदी जैसे सफेद धब्बे और धारियां",
        "पत्तियां मुड़ जाती हैं और विकृत हो जाती हैं",
        "पत्तियों के सिरे सूख जाते हैं और कंद का आकार छोटा रह जाता है",
      ],
      prevention: [
        "Install blue and yellow sticky traps @ 20-25 traps/acre",
        "Maintain adequate soil moisture with timely irrigation",
        "Sprinkle water on leaves occasionally to dislodge thrips",
      ],
      preventionMr: [
        "शेतात एकरी २०-२५ निळे आणि पिवळे चिकट सापळे लावा",
        "वेळेवर पाणी देऊन जमिनीत ओलावा टिकवून ठेवा",
        "तुषार सिंचनाने पाणी दिल्यास थ्रिप्सची संख्या नियंत्रणात राहते",
      ],
      preventionHi: [
        "खेत में 20-25 नीले और पीले चिपचिपे जाल लगाएं",
        "समय पर सिंचाई करके मिट्टी में नमी बनाए रखें",
        "फव्वारा सिंचाई से थ्रिप्स की संख्या कम होती है",
      ],
      treatment: "Spray Fipronil 5% SC @ 1.5ml/L or Spinetoram 11.7% SC @ 1ml/L with non-ionic sticker.",
      treatmentMr: "रीजंट (फिप्रोनिल ५% एससी) १.५ मिली/लिटर किंवा डेलिगेट (स्पिनेटोरम) १ मिली/लिटर पाण्यात स्टिकर मिसळून फवारा.",
      treatmentHi: "फिप्रोनिल 5% एससी 1.5 मिली/लीटर या स्पिनेटोरम 1 मिली/लीटर पानी में स्टीकर मिलाकर छिड़कें।",
    ),
  ];

  List<DiseaseModel> get allDiseases => _liveDiseases;

  List<DiseaseModel> get filteredDiseases {
    if (searchQuery.trim().isEmpty) {
      return _liveDiseases;
    }
    final q = searchQuery.toLowerCase().trim();
    return _liveDiseases.where((disease) {
      return disease.nameEn.toLowerCase().contains(q) ||
          disease.nameMr.contains(q) ||
          disease.nameHi.contains(q) ||
          disease.scientificName.toLowerCase().contains(q);
    }).toList();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    update();
    if (query.trim().length >= 2) {
      searchDiseasesRemote(query.trim());
    }
  }

  List<Map<String, dynamic>> selectedTreatments = [];
  List<Map<String, dynamic>> selectedSprays = [];
  List<Map<String, dynamic>> selectedOrganicTreatments = [];

  Future<void> searchDiseasesRemote(String query) async {
    if (!getIt.isRegistered<NetworkService>()) return;
    try {
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.diseaseSearch,
        queryParameters: {'q': query, 'page': 1, 'limit': 25},
        unauthorizedFallback: true,
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        update();
      }
    } catch (_) {}
  }

  Future<void> fetchDiseaseExtras(String diseaseId) async {
    if (!getIt.isRegistered<NetworkService>()) return;
    // Skip UUID-only backend calls when ID is a local preset slug
    final isUuid = RegExp(r'^[0-9a-fA-F-]{32,36}$').hasMatch(diseaseId);
    if (!isUuid) return;

    try {
      final trResp = await getIt<NetworkService>().getRequest(
        EndPoint.diseaseTreatmentByDisease(diseaseId),
        unauthorizedFallback: true,
      );
      if (trResp is Map && trResp['data'] is Map && trResp['data']['items'] is List) {
        selectedTreatments =
            (trResp['data']['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}

    try {
      final spResp = await getIt<NetworkService>().getRequest(
        EndPoint.sprayRecommendationsByDisease(diseaseId),
        unauthorizedFallback: true,
      );
      if (spResp is Map && spResp['data'] is Map && spResp['data']['items'] is List) {
        selectedSprays =
            (spResp['data']['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}

    try {
      final orgResp = await getIt<NetworkService>().getRequest(
        EndPoint.organicTreatmentByDisease(diseaseId),
        unauthorizedFallback: true,
      );
      if (orgResp is Map && orgResp['data'] is Map && orgResp['data']['items'] is List) {
        selectedOrganicTreatments =
            (orgResp['data']['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}

    update();
  }

  void selectDisease(DiseaseModel disease) {
    selectedDisease = disease;
    selectedTreatments = [];
    selectedSprays = [];
    selectedOrganicTreatments = [];
    update();
    fetchDiseaseExtras(disease.id);
  }
}
