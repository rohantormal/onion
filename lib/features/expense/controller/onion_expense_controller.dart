import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/services/app_state_service.dart';
import '../../profile/controller/profile_controller.dart';
import '../model/onion_expense_model.dart';

class OnionExpenseController extends GetxController {
  final List<OnionExpenseItem> _expenses = [];
  List<OnionExpenseItem> get expenses => List.unmodifiable(_expenses);

  String _selectedCategoryFilter = 'all'; // 'all', 'fertilizer', 'medicine', 'seed', 'labor', 'other'
  String get selectedCategoryFilter => _selectedCategoryFilter;

  @override
  void onInit() {
    super.onInit();
    _loadExpenses();
  }

  // Pre-loaded realistic sample data for Maharashtra onion farmer
  static final List<OnionExpenseItem> defaultSampleExpenses = [
    const OnionExpenseItem(
      id: "exp_1",
      category: "fertilizer",
      title: "१०:२६:२६ खत (महाधन)",
      quantity: "२ गोण्या (१०० किलो)",
      amount: 3200.0,
      date: "०५ ऑक्टोबर २०२६",
      notes: "कांदा पुनर्लागवड बेस डोस (Basal Dose)",
    ),
    const OnionExpenseItem(
      id: "exp_2",
      category: "seed",
      title: "फुले समर्थ कांदा बियाणे",
      quantity: "३ किलो",
      amount: 4500.0,
      date: "१५ ऑगस्ट २०२६",
      notes: "रोपवाटिका बियाणे पेरणी",
    ),
    const OnionExpenseItem(
      id: "exp_3",
      category: "labor",
      title: "कांदा पुनर्लागवड मजुरी",
      quantity: "८ महिला मजूर",
      amount: 3200.0,
      date: "०६ ऑक्टोबर २०२६",
      notes: "१.५ एकर कांदा पुनर्लागवड",
    ),
    const OnionExpenseItem(
      id: "exp_4",
      category: "fertilizer",
      title: "युरिया + सल्फर (गंधक)",
      quantity: "१ गोणी युरिया + १० किलो सल्फर",
      amount: 1450.0,
      date: "२२ ऑक्टोबर २०२६",
      notes: "लागवडीनंतर १५ दिवसांनी पहिला खत हप्ता",
    ),
    const OnionExpenseItem(
      id: "exp_5",
      category: "medicine",
      title: "कस्टोडिया बुरशीनाशक फवारणी",
      quantity: "५०० मिली (१० पंप)",
      amount: 1850.0,
      date: "०२ नोव्हेंबर २०२६",
      notes: "जांभळा करपा प्रतिबंधक पहिली फवारणी + स्टिकर",
    ),
    const OnionExpenseItem(
      id: "exp_6",
      category: "medicine",
      title: "कराटे कीटकनाशक (थ्रिप्स नियंत्रण)",
      quantity: "२५० मिली (८ पंप)",
      amount: 920.0,
      date: "१० नोव्हेंबर २०२६",
      notes: "कांदा पानावरील थ्रिप्स (पिवळे डाग) नियंत्रण",
    ),
    const OnionExpenseItem(
      id: "exp_7",
      category: "medicine",
      title: "१९:१९:१९ विद्राव्य खत + टॉनिक फवारणी",
      quantity: "१ किलो + ५०० मिली टॉनिक",
      amount: 750.0,
      date: "१५ नोव्हेंबर २०२६",
      notes: "शाकीय वाढ व नवीन फुटवे येण्यासाठी फवारणी",
    ),
    const OnionExpenseItem(
      id: "exp_8",
      category: "labor",
      title: "खुरपणी व तण नियंत्रण मजुरी",
      quantity: "४ मजूर",
      amount: 1600.0,
      date: "१८ नोव्हेंबर २०२६",
      notes: "कांदा वाफ्यांमधील पहिली खुरपणी",
    ),
  ];

  void _loadExpenses() {
    _expenses.clear();

    if (AppStateService.isStorageInitialized) {
      try {
        final box = GetStorage();
        final raw = box.read(LocalStorageKeyStrings.onionExpenses);
        if (raw != null) {
          if (raw is List) {
            for (final item in raw) {
              if (item is Map) {
                _expenses.add(OnionExpenseItem.fromMap(Map<String, dynamic>.from(item)));
              }
            }
          } else if (raw is String && raw.isNotEmpty) {
            final decoded = jsonDecode(raw);
            if (decoded is List) {
              for (final item in decoded) {
                if (item is Map) {
                  _expenses.add(OnionExpenseItem.fromMap(Map<String, dynamic>.from(item)));
                }
              }
            }
          }
        }
      } catch (_) {
        // Fallback on error
      }
    }

    if (_expenses.isEmpty) {
      _expenses.addAll(defaultSampleExpenses);
    }
    update();
  }

  void _saveExpenses() {
    if (AppStateService.isStorageInitialized) {
      try {
        final box = GetStorage();
        final list = _expenses.map((e) => e.toMap()).toList();
        box.write(LocalStorageKeyStrings.onionExpenses, list);
      } catch (_) {}
    }
  }

  void setFilter(String category) {
    _selectedCategoryFilter = category;
    update();
  }

  List<OnionExpenseItem> get filteredExpenses {
    if (_selectedCategoryFilter == 'all') {
      return List.unmodifiable(_expenses);
    }
    return _expenses.where((e) => e.category == _selectedCategoryFilter).toList();
  }

  double get totalExpense {
    return _expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  double get fertilizerTotal {
    return _expenses
        .where((e) => e.category == 'fertilizer')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get medicineTotal {
    return _expenses
        .where((e) => e.category == 'medicine')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get seedTotal {
    return _expenses
        .where((e) => e.category == 'seed')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get laborTotal {
    return _expenses
        .where((e) => e.category == 'labor')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get otherTotal {
    return _expenses
        .where((e) => e.category == 'other')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  int get fertilizerCount {
    return _expenses.where((e) => e.category == 'fertilizer').length;
  }

  int get medicineCount {
    return _expenses.where((e) => e.category == 'medicine').length;
  }

  double get costPerAcre {
    double acreage = 4.5;
    if (Get.isRegistered<ProfileController>()) {
      acreage = Get.find<ProfileController>().farmAcreage;
    }
    if (acreage <= 0) acreage = 1.0;
    return totalExpense / acreage;
  }

  void addExpense({
    required String category,
    required String title,
    required String quantity,
    required double amount,
    required String date,
    String notes = "",
    String? imagePath,
  }) {
    final newId = "exp_${DateTime.now().millisecondsSinceEpoch}";
    final item = OnionExpenseItem(
      id: newId,
      category: category,
      title: title,
      quantity: quantity,
      amount: amount,
      date: date,
      notes: notes,
      imagePath: imagePath,
    );
    _expenses.insert(0, item);
    _saveExpenses();
    update();
  }

  void updateExpense({
    required String id,
    required String category,
    required String title,
    required String quantity,
    required double amount,
    required String date,
    String notes = "",
    String? imagePath,
  }) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      _expenses[index] = OnionExpenseItem(
        id: id,
        category: category,
        title: title,
        quantity: quantity,
        amount: amount,
        date: date,
        notes: notes,
        imagePath: imagePath,
      );
      _saveExpenses();
      update();
    }
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    _saveExpenses();
    update();
  }

  void resetToDefaults() {
    _expenses.clear();
    _expenses.addAll(defaultSampleExpenses);
    _saveExpenses();
    update();
  }
}
