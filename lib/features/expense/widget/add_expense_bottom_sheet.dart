import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/onion_expense_controller.dart';
import '../model/onion_expense_model.dart';

class AddExpenseBottomSheet extends StatefulWidget {
  final OnionExpenseController controller;
  final String lang;
  final OnionExpenseItem? existingItem;

  const AddExpenseBottomSheet({
    super.key,
    required this.controller,
    required this.lang,
    this.existingItem,
  });

  static void show(
    BuildContext context, {
    required OnionExpenseController controller,
    required String lang,
    OnionExpenseItem? existingItem,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddExpenseBottomSheet(
        controller: controller,
        lang: lang,
        existingItem: existingItem,
      ),
    );
  }

  @override
  State<AddExpenseBottomSheet> createState() => _AddExpenseBottomSheetState();
}

class _AddExpenseBottomSheetState extends State<AddExpenseBottomSheet> {
  late String _selectedCategory;
  late TextEditingController _titleController;
  late TextEditingController _quantityController;
  late TextEditingController _amountController;
  late TextEditingController _dateController;
  late TextEditingController _notesController;
  String? _selectedImagePath;

  final Map<String, List<String>> _quickChips = {
    'fertilizer': [
      "१०:२६:२६ खत",
      "१२:३२:१६ खत",
      "युरिया (Urea)",
      "डीएपी (DAP)",
      "सल्फर (गंधक)",
      "पोटॅश (MOP)",
      "०:५२:३४ विद्राव्य खत",
      "१३:००:४५",
    ],
    'medicine': [
      "कस्टोडिया बुरशीनाशक",
      "कराटे कीटकनाशक (थ्रिप्स)",
      "अमिस्टार टॉप (करपा)",
      "साफ बुरशीनाशक",
      "अक्टारा कीटकनाशक",
      "नेटिव्हो (Nativo)",
      "१९:१९:१९ + सूक्ष्म अन्नद्रव्य",
    ],
    'seed': [
      "फुले समर्थ बियाणे",
      "प्रशांत कांदा बियाणे",
      "पंचगंगा कांदा बियाणे",
      "कांदा रोपे खरेदी",
    ],
    'labor': [
      "कांदा पुनर्लागवड मजुरी",
      "खुरपणी मजुरी",
      "फवारणी मजुरी",
      "कांदा काढणी व कापणे",
    ],
    'other': [
      "ट्रॅक्टर रोटर व मशागत",
      "सिंचन व ठिबक दुरुस्ती",
      "कांदा गोणी व सुतळी",
      "मार्केट वाहतूक खर्च",
    ],
  };

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _selectedCategory = item?.category ?? 'fertilizer';
    _titleController = TextEditingController(text: item?.title ?? '');
    _quantityController = TextEditingController(text: item?.quantity ?? '');
    _amountController = TextEditingController(
      text: item != null ? item.amount.toInt().toString() : '',
    );

    final now = DateTime.now();
    final defaultDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    _dateController = TextEditingController(text: item?.date ?? defaultDate);
    _notesController = TextEditingController(text: item?.notes ?? '');
    _selectedImagePath = item?.imagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isEditing = widget.existingItem != null;

    final sheetTitle = isEditing
        ? (lang == AppStrings.langMr
            ? "खर्च नोंद बदला"
            : lang == AppStrings.langHi
                ? "खर्च विवरण बदलें"
                : "Edit Expense")
        : (lang == AppStrings.langMr
            ? "नवीन कांदा खर्च नोंदवा"
            : lang == AppStrings.langHi
                ? "नया प्याज खर्च जोड़ें"
                : "Add New Crop Expense");

    final categories = [
      {'key': 'fertilizer', 'label': lang == AppStrings.langMr ? "🌿 खते" : lang == AppStrings.langHi ? "🌿 खाद" : "🌿 Fertilizer"},
      {'key': 'medicine', 'label': lang == AppStrings.langMr ? "🧪 औषध/फवारणी" : lang == AppStrings.langHi ? "🧪 दवाई/छिड़काव" : "🧪 Medicine/Spray"},
      {'key': 'seed', 'label': lang == AppStrings.langMr ? "🌾 बियाणे" : lang == AppStrings.langHi ? "🌾 बीज" : "🌾 Seed"},
      {'key': 'labor', 'label': lang == AppStrings.langMr ? "👨‍🌾 मजुरी" : lang == AppStrings.langHi ? "👨‍🌾 मजदूरी" : "👨‍🌾 Labor"},
      {'key': 'other', 'label': lang == AppStrings.langMr ? "⚙️ इतर" : lang == AppStrings.langHi ? "⚙️ अन्य" : "⚙️ Other"},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grab handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    sheetTitle,
                    style: AppTextStyle.cardTitle.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Category Selector
              Text(
                lang == AppStrings.langMr
                    ? "खर्चाचा प्रकार निवडा:"
                    : lang == AppStrings.langHi
                        ? "खर्च का प्रकार चुनें:"
                        : "Select Category:",
                style: AppTextStyle.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final isSelected = _selectedCategory == cat['key'];
                  return ChoiceChip(
                    label: Text(
                      cat['label']!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.textFieldGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.containerBorder,
                      ),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = cat['key']!;
                        });
                      }
                    },
                  );
                }).toList(),
              ),

              // Quick suggestion chips
              if (_quickChips.containsKey(_selectedCategory)) ...[
                const SizedBox(height: 10),
                Text(
                  lang == AppStrings.langMr
                      ? "नेहमीचे पर्याय (क्लिक करा):"
                      : lang == AppStrings.langHi
                          ? "त्वरित सुझाव:"
                          : "Quick Suggestions:",
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickChips[_selectedCategory]!.map((chipText) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(chipText, style: const TextStyle(fontSize: 11)),
                          backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.4),
                          side: const BorderSide(color: AppColors.containerBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          onPressed: () {
                            setState(() {
                              _titleController.text = chipText;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // Title Field
              _buildInputLabel(
                lang == AppStrings.langMr
                    ? "खत / औषध / कामाचे नाव *"
                    : lang == AppStrings.langHi
                        ? "खाद / दवाई / कार्य का नाम *"
                        : "Item / Medicine / Work Name *",
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: lang == AppStrings.langMr
                      ? "उदा. १०:२६:२६, कस्टोडिया, युरिया"
                      : "e.g. 10:26:26, Custodia, Urea",
                  hintStyle: const TextStyle(fontSize: 13, color: AppColors.textTertiary),
                  prefixIcon: const Icon(Icons.edit_note_rounded, color: AppColors.primary),
                  filled: true,
                  fillColor: AppColors.textFieldGrey,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.containerBorder),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Quantity and Amount row
              Row(
                children: [
                  // Quantity
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel(
                          lang == AppStrings.langMr
                              ? "प्रमाण / मात्रा *"
                              : lang == AppStrings.langHi
                                  ? "मात्रा *"
                                  : "Quantity *",
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _quantityController,
                          decoration: InputDecoration(
                            hintText: lang == AppStrings.langMr ? "उदा. २ बॅग, ५०० ml" : "e.g. 2 bags, 500ml",
                            hintStyle: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
                            prefixIcon: const Icon(Icons.scale_rounded, color: AppColors.primary, size: 20),
                            filled: true,
                            fillColor: AppColors.textFieldGrey,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.containerBorder),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Amount (Rs)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel(
                          lang == AppStrings.langMr
                              ? "खर्च (रुपये ₹) *"
                              : lang == AppStrings.langHi
                                  ? "खर्च (रुपये ₹) *"
                                  : "Cost (₹) *",
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: "₹ 1500",
                            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textTertiary),
                            prefixIcon: const Icon(Icons.currency_rupee_rounded, color: AppColors.primary, size: 20),
                            filled: true,
                            fillColor: AppColors.textFieldGrey,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.containerBorder),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Date Field
              _buildInputLabel(
                lang == AppStrings.langMr
                    ? "तारीख (खर्च / फवारणी दिवस)"
                    : lang == AppStrings.langHi
                        ? "तारीख (खर्च / छिड़काव दिन)"
                        : "Date (Day of Application)",
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _dateController,
                decoration: InputDecoration(
                  hintText: "DD/MM/YYYY",
                  prefixIcon: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 20),
                  filled: true,
                  fillColor: AppColors.textFieldGrey,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.containerBorder),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Notes / Remark Field
              _buildInputLabel(
                lang == AppStrings.langMr
                    ? "टीप / उद्देश (ऐच्छिक)"
                    : lang == AppStrings.langHi
                        ? "उद्देश / टिप्पणी (वैकल्पिक)"
                        : "Purpose / Notes (Optional)",
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  hintText: lang == AppStrings.langMr
                      ? "उदा. जांभळा करपा नियंत्रण, लागवडीनंतर १५ दिवस"
                      : "e.g. For purple blotch defense, basal dose",
                  hintStyle: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
                  prefixIcon: const Icon(Icons.description_outlined, color: AppColors.primary, size: 20),
                  filled: true,
                  fillColor: AppColors.textFieldGrey,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.containerBorder),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Photo Picker Section
              _buildInputLabel(
                lang == AppStrings.langMr
                    ? "खत / औषध किंवा पावतीचा फोटो (ऐच्छिक)"
                    : lang == AppStrings.langHi
                        ? "खाद / दवाई या बिल का फोटो (वैकल्पिक)"
                        : "Fertilizer / Spray / Bill Photo (Optional)",
              ),
              const SizedBox(height: 6),

              if (_selectedImagePath == null)
                InkWell(
                  onTap: _showPhotoOptionSheet,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_a_photo_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppStrings.langMr
                                    ? "फोटो जोडा (कॅमेरा / गॅलरी)"
                                    : "Attach Photo (Camera / Gallery)",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lang == AppStrings.langMr
                                    ? "खताची गोणी, औषधाची बाटली किंवा बिल"
                                    : "Bag, bottle, or shop receipt",
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.containerBorder),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 50,
                          height: 50,
                          child: _buildImageWidget(_selectedImagePath!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.primary,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  lang == AppStrings.langMr
                                      ? "फोटो जोडला आहे"
                                      : "Photo Attached",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            InkWell(
                              onTap: _showPhotoOptionSheet,
                              child: Text(
                                lang == AppStrings.langMr ? "फोटो बदला (Change)" : "Change Photo",
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.onionRed),
                        onPressed: () {
                          setState(() {
                            _selectedImagePath = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveEntry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    isEditing
                        ? (lang == AppStrings.langMr ? "बदल जतन करा" : "Update Entry")
                        : (lang == AppStrings.langMr ? "खर्च नोंद जतन करा" : "Save Expense Entry"),
                    style: AppTextStyle.buttonMedium.copyWith(
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: AppTextStyle.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    );
  }

  void _saveEntry() {
    final title = _titleController.text.trim();
    final quantity = _quantityController.text.trim();
    final amountText = _amountController.text.trim();
    final date = _dateController.text.trim();
    final notes = _notesController.text.trim();

    if (title.isEmpty) {
      _showToast(
        widget.lang == AppStrings.langMr
            ? "कृपया खत/औषध/कामाचे नाव टाका"
            : "Please enter item name",
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showToast(
        widget.lang == AppStrings.langMr
            ? "कृपया योग्य खर्च रक्कम टाका"
            : "Please enter valid amount",
      );
      return;
    }

    if (widget.existingItem != null) {
      widget.controller.updateExpense(
        id: widget.existingItem!.id,
        category: _selectedCategory,
        title: title,
        quantity: quantity.isEmpty ? "१" : quantity,
        amount: amount,
        date: date.isEmpty ? "आज" : date,
        notes: notes,
        imagePath: _selectedImagePath,
      );
    } else {
      widget.controller.addExpense(
        category: _selectedCategory,
        title: title,
        quantity: quantity.isEmpty ? "१" : quantity,
        amount: amount,
        date: date.isEmpty ? "आज" : date,
        notes: notes,
        imagePath: _selectedImagePath,
      );
    }

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.lang == AppStrings.langMr
                    ? "कांदा खर्च यशस्वीरीत्या नोंदवला गेला!"
                    : "Expense entry saved successfully!",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.onionRed,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (_) {
      // Graceful fallback
    }
  }

  void _showPhotoOptionSheet() {
    final lang = widget.lang;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  lang == AppStrings.langMr
                      ? "खत / औषधाचा फोटो निवडा"
                      : "Select Photo",
                  style: AppTextStyle.cardTitle.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF1B5E20)),
                  ),
                  title: Text(
                    lang == AppStrings.langMr ? "कॅमेरा (Camera)" : "Camera",
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    lang == AppStrings.langMr ? "कॅमेरामधून नवीन फोटो काढा" : "Take new photo with camera",
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: Color(0xFF1565C0)),
                  ),
                  title: Text(
                    lang == AppStrings.langMr ? "गॅलरी (Gallery)" : "Gallery",
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    lang == AppStrings.langMr ? "गॅलरीमधून फोटो निवडा" : "Pick from gallery",
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_selectedImagePath != null) ...[
                  const SizedBox(height: 6),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.onionRedLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: AppColors.onionRed),
                    ),
                    title: Text(
                      lang == AppStrings.langMr ? "फोटो काढून टाका" : "Remove Photo",
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.onionRed),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() {
                        _selectedImagePath = null;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageWidget(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    if (kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, color: AppColors.textTertiary),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.image_rounded, color: AppColors.primary),
    );
  }
}
