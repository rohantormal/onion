import 'package:flutter/material.dart';

class OnionExpenseItem {
  final String id;
  final String category; // 'fertilizer', 'medicine', 'seed', 'labor', 'other'
  final String title;
  final String quantity;
  final double amount;
  final String date;
  final String notes;
  final String? imagePath;

  const OnionExpenseItem({
    required this.id,
    required this.category,
    required this.title,
    required this.quantity,
    required this.amount,
    required this.date,
    this.notes = "",
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'title': title,
      'quantity': quantity,
      'amount': amount,
      'date': date,
      'notes': notes,
      'imagePath': imagePath,
    };
  }

  factory OnionExpenseItem.fromMap(Map<String, dynamic> map) {
    return OnionExpenseItem(
      id: map['id']?.toString() ?? '',
      category: map['category']?.toString() ?? 'other',
      title: map['title']?.toString() ?? '',
      quantity: map['quantity']?.toString() ?? '',
      amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
      date: map['date']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      imagePath: map['imagePath']?.toString(),
    );
  }

  String getCategoryTitle(String lang) {
    switch (category) {
      case 'fertilizer':
        if (lang == 'mr') return "खत (Fertilizer)";
        if (lang == 'hi') return "खाद / उर्वरक";
        return "Fertilizer";
      case 'medicine':
        if (lang == 'mr') return "औषध / फवारणी (Medicine)";
        if (lang == 'hi') return "दवाई / छिड़काव";
        return "Medicine / Spray";
      case 'seed':
        if (lang == 'mr') return "बियाणे / रोपे (Seeds)";
        if (lang == 'hi') return "बीज / पौध";
        return "Seeds / Seedlings";
      case 'labor':
        if (lang == 'mr') return "मजुरी (Labor)";
        if (lang == 'hi') return "मजदूरी (Labor)";
        return "Labor";
      case 'other':
      default:
        if (lang == 'mr') return "इतर खर्च";
        if (lang == 'hi') return "अन्य खर्च";
        return "Other";
    }
  }

  IconData getCategoryIcon() {
    switch (category) {
      case 'fertilizer':
        return Icons.eco_rounded;
      case 'medicine':
        return Icons.science_rounded;
      case 'seed':
        return Icons.grain_rounded;
      case 'labor':
        return Icons.people_alt_rounded;
      case 'other':
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color getCategoryColor() {
    switch (category) {
      case 'fertilizer':
        return const Color(0xFF2E7D32); // Green
      case 'medicine':
        return const Color(0xFF00796B); // Teal
      case 'seed':
        return const Color(0xFFE65100); // Amber orange
      case 'labor':
        return const Color(0xFF6A1B9A); // Purple
      case 'other':
      default:
        return const Color(0xFF455A64); // Blue grey
    }
  }

  Color getCategoryBgColor() {
    switch (category) {
      case 'fertilizer':
        return const Color(0xFFE8F5E9);
      case 'medicine':
        return const Color(0xFFE0F2F1);
      case 'seed':
        return const Color(0xFFFFF3E0);
      case 'labor':
        return const Color(0xFFF3E5F5);
      case 'other':
      default:
        return const Color(0xFFECEFF1);
    }
  }
}
