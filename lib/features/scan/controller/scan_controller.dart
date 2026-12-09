import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';
import '../../history/controller/history_controller.dart';
import '../../home/controller/home_controller.dart';

class ScanController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final NetworkService _network = getIt<NetworkService>();

  // Camera Controller
  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  bool isCameraInitialized = false;
  bool isCameraLoading = false;
  String? cameraError;

  bool isFlashOn = false;
  bool isAnalyzing = false;
  bool isReportSaved = false;
  String? analysisError;

  // Selected or captured sample
  XFile? capturedFile;
  String? capturedImagePath;
  Uint8List? capturedImageBytes;
  String capturedImageName = "onion_leaf_sample.jpg";

  // Live Scan IDs & AI Diagnostic Results
  String? lastScanId;
  String? lastDiseaseId;
  String predictionStatus = "completed";
  bool isUncertain = false;
  String disclaimer = "";
  String detectedDisease = "Purple Blotch";
  String diseaseNameMr = "जांभळा करपा";
  int confidencePercentage = 0;
  String scientificName = "";
  String severity = "Medium";
  List<String> symptoms = [];
  List<String> prevention = [];
  String treatment = "";
  String recommendedFungicide = "";
  String recommendedDose = "";
  String recommendedTiming = "";
  String recommendedPrecautions = "";

  @override
  void onInit() {
    super.onInit();
    initCamera();
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }

  Future<void> initCamera() async {
    isCameraLoading = true;
    cameraError = null;
    update();

    try {
      cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        cameraController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await cameraController!.initialize();
        isCameraInitialized = true;
      } else {
        cameraError = "No camera found on this device";
      }
    } catch (e) {
      cameraError = "कॅमेरा सुरू करताना अडचण आली: $e";
      isCameraInitialized = false;
    } finally {
      isCameraLoading = false;
      update();
    }
  }

  Future<void> toggleFlash() async {
    if (cameraController == null || !isCameraInitialized) return;
    try {
      if (isFlashOn) {
        await cameraController!.setFlashMode(FlashMode.off);
        isFlashOn = false;
      } else {
        await cameraController!.setFlashMode(FlashMode.torch);
        isFlashOn = true;
      }
      update();
    } catch (_) {}
  }

  Future<bool> takePicture() async {
    if (cameraController == null || !isCameraInitialized) {
      return await pickFromGallery();
    }
    try {
      final XFile photo = await cameraController!.takePicture();
      capturedFile = photo;
      capturedImagePath = photo.path;
      capturedImageName = photo.name;
      capturedImageBytes = await photo.readAsBytes();
      analysisError = null;
      update();
      return true;
    } catch (e) {
      return await pickFromGallery();
    }
  }

  Future<bool> captureFromCamera() async => await takePicture();

  Future<bool> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (image != null) {
        capturedFile = image;
        capturedImagePath = image.path;
        capturedImageName = image.name;
        capturedImageBytes = await image.readAsBytes();
        analysisError = null;
        update();
        return true;
      }
    } catch (_) {}
    return false;
  }

  static String _marathiDiseaseTitle(String className) {
    switch (className.trim().toLowerCase()) {
      case 'healthy':
        return "निरोगी पीक (Healthy)";
      case 'purple blotch':
        return "जांभळा करपा (Purple Blotch)";
      case 'downy mildew':
        return "केवडा / डाऊनी मिल्ड्यू";
      case 'stemphylium blight':
        return "स्टेमफिलियम करपा";
      case 'botrytis blight':
        return "बोट्रायटिस करपा";
      default:
        return "अस्पष्ट / ओळखता आले नाही";
    }
  }

  void _applyAnalysisPayload(Map<String, dynamic> data) {
    lastScanId = data['scan_id']?.toString() ?? lastScanId;
    lastDiseaseId = data['disease_id']?.toString();
    predictionStatus = data['prediction_status']?.toString() ?? 'completed';
    isUncertain = data['is_uncertain'] == true;
    disclaimer = data['disclaimer']?.toString() ?? '';

    final rawConf = data['confidence'];
    confidencePercentage = rawConf is num ? (rawConf.toDouble() * 100).round() : 0;

    final prediction = data['prediction']?.toString();
    if (prediction == null || prediction.trim().isEmpty) {
      detectedDisease = predictionStatus == 'no_leaf_detected'
          ? "No Onion Leaf Detected"
          : "Unclear / Invalid Leaf Image";
      diseaseNameMr = predictionStatus == 'no_leaf_detected'
          ? "कांद्याचे पान स्पष्ट दिसत नाही"
          : "अस्पष्ट फोटो - पुन्हा फोटो काढा";
    } else {
      detectedDisease = prediction;
      diseaseNameMr = _marathiDiseaseTitle(prediction);
    }

    symptoms = [];
    final details = data['details'];
    if (details is Map) {
      final obs = details['observed_symptoms']?.toString();
      final reason = details['reasoning']?.toString();
      final warn = details['quality_warning']?.toString();
      if (obs != null && obs.trim().isNotEmpty) symptoms.add(obs.trim());
      if (reason != null && reason.trim().isNotEmpty) symptoms.add(reason.trim());
      if (warn != null && warn.trim().isNotEmpty) symptoms.add(warn.trim());
    }
    if (symptoms.isEmpty && disclaimer.isNotEmpty) {
      symptoms.add(disclaimer);
    }
  }

  Future<void> _fetchVerifiedRecommendations(String scanId) async {
    recommendedFungicide = "Consult local Krishi Vigyan Kendra before spraying";
    recommendedDose = "No chemical spray recommended yet";
    recommendedTiming = "Inspect foliage and confirm symptoms";
    recommendedPrecautions =
        "Wear gloves and mask while handling agricultural inputs.";
    treatment = disclaimer;

    try {
      final recResp = await _network.getRequest(EndPoint.scanRecommendations(scanId));
      if (recResp is Map && recResp['data'] is Map) {
        final rec = recResp['data'] as Map;

        final sprays = rec['spray_recommendations'];
        if (sprays is List && sprays.isNotEmpty && sprays.first is Map) {
          final topSpray = sprays.first as Map;
          recommendedFungicide = topSpray['product_name']?.toString() ??
              topSpray['active_ingredient']?.toString() ??
              recommendedFungicide;
          final dosage = topSpray['dosage']?.toString() ?? '';
          final unit = topSpray['dosage_unit']?.toString() ?? '';
          if (dosage.isNotEmpty) {
            recommendedDose = '$dosage $unit'.trim();
          }
          recommendedTiming =
              topSpray['application_timing']?.toString() ?? recommendedTiming;
          recommendedPrecautions =
              topSpray['precautions']?.toString() ?? recommendedPrecautions;
        } else if (detectedDisease.toLowerCase().contains('healthy')) {
          recommendedFungicide = "Healthy Crop - No Chemical Spray Needed";
          recommendedDose = "Preventive monitoring only";
          recommendedTiming = "Weekly field inspection";
        }

        final trList = rec['treatment'];
        if (trList is List && trList.isNotEmpty && trList.first is Map) {
          final tr = trList.first as Map;
          final overview = tr['treatment_overview']?.toString() ?? '';
          final chem = tr['chemical_treatment_info']?.toString() ?? '';
          treatment = [overview, chem].where((s) => s.trim().isNotEmpty).join('\n');
        }

        final tips = rec['preventive_tips'];
        if (tips is List && tips.isNotEmpty) {
          prevention = tips
              .map((item) =>
                  item is Map ? (item['description']?.toString() ?? item['title']?.toString() ?? '') : item.toString())
              .where((s) => s.trim().isNotEmpty)
              .toList();
        }
      }

      if (lastDiseaseId != null && lastDiseaseId!.isNotEmpty) {
        final disResp = await _network.getRequest(
          EndPoint.diseaseById(lastDiseaseId!),
          unauthorizedFallback: true,
        );
        if (disResp is Map && disResp['data'] is Map) {
          final d = disResp['data'] as Map;
          scientificName = d['scientific_name']?.toString() ?? scientificName;
          final sText = d['symptoms']?.toString();
          if (sText != null && sText.trim().isNotEmpty && !symptoms.contains(sText.trim())) {
            symptoms.insert(0, sText.trim());
          }
          final pText = d['prevention']?.toString();
          if (pText != null && pText.trim().isNotEmpty && prevention.isEmpty) {
            prevention.add(pText.trim());
          }
        }
      }
    } catch (_) {}
  }

  /// Upload image -> Run real Gemini AI backend analysis -> Load verified recommendations
  Future<bool> runAnalysis({String? imagePath}) async {
    isAnalyzing = true;
    isReportSaved = false;
    analysisError = null;
    update();

    try {
      final pathToUpload = imagePath ?? capturedImagePath;
      if ((capturedImageBytes == null || capturedImageBytes!.isEmpty) &&
          (pathToUpload == null || pathToUpload.isEmpty)) {
        throw const ApiException(
          message: "कृपया आधी कांद्याच्या पानाचा फोटो निवडा (Please capture or select a leaf photo first).",
          errorCode: "INVALID_IMAGE",
        );
      }

      final farmId = AppStateService.to().primaryFarmId;
      final uploadResp = await _network.postFileRequest(
        EndPoint.scanUpload,
        filePath: pathToUpload,
        bytes: capturedImageBytes,
        fileName: capturedImageName,
        extraBody: (farmId != null && farmId.isNotEmpty) ? {'farm_id': farmId} : null,
      );

      if (uploadResp is! Map || uploadResp['data'] is! Map) {
        throw const ApiException(message: "Unexpected response while uploading leaf image.");
      }

      final scanId = uploadResp['data']['scan_id']?.toString() ?? '';
      if (scanId.isEmpty) {
        throw const ApiException(message: "Server did not return a valid scan ID.");
      }
      lastScanId = scanId;

      final analyzeResp = await _network.postRequest(EndPoint.scanAnalyze(scanId));
      if (analyzeResp is! Map || analyzeResp['data'] is! Map) {
        throw const ApiException(message: "Unexpected response from AI analysis.");
      }

      _applyAnalysisPayload(Map<String, dynamic>.from(analyzeResp['data'] as Map));
      await _fetchVerifiedRecommendations(scanId);

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetchDashboard();
      }
      if (Get.isRegistered<HistoryController>()) {
        Get.find<HistoryController>().fetchHistory();
      }

      isAnalyzing = false;
      update();
      return true;
    } catch (e) {
      analysisError = NetworkService.extractErrorMessage(
        e,
        fallback: "AI तपासणी पूर्ण होऊ शकली नाही. कृपया पुन्हा प्रयत्न करा.",
      );
      isAnalyzing = false;
      update();
      return false;
    }
  }

  /// Load stored AI scan result + recommendations for History / Recent Scans view
  Future<bool> loadExistingScanResult(String scanId) async {
    if (scanId.isEmpty) return false;
    isAnalyzing = true;
    analysisError = null;
    lastScanId = scanId;
    capturedImageBytes = null;
    update();

    try {
      final resp = await _network.getRequest(EndPoint.scanResult(scanId));
      if (resp is Map && resp['data'] is Map) {
        _applyAnalysisPayload(Map<String, dynamic>.from(resp['data'] as Map));
        await _fetchVerifiedRecommendations(scanId);
        isAnalyzing = false;
        update();
        return true;
      }
    } catch (e) {
      analysisError = NetworkService.extractErrorMessage(e);
    }

    isAnalyzing = false;
    update();
    return false;
  }

  Future<void> saveReport() async {
    isReportSaved = true;
    update();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().fetchDashboard();
    }
    if (Get.isRegistered<HistoryController>()) {
      await Get.find<HistoryController>().fetchHistory();
    }
  }
}
