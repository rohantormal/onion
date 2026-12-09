import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/notification_controller.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());
    final lang = AppStateService.to().currentLanguage;
    final title = lang == AppStrings.langMr
        ? "सूचना व वेळापत्रक"
        : lang == AppStrings.langHi
            ? "सूचनाएं और रिमाइंडर"
            : "Notifications & Reminders";

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
            onPressed: () => context.go(AppRoutes.profile),
          ),
          title: Text(title, style: AppTextStyle.appBarTitle),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: ctrl.markAllRead,
              child: const Text("Read All"),
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: "Alerts"),
              Tab(text: "Reminders"),
              Tab(text: "Preferences"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          onPressed: () => _showAddReminderDialog(context, ctrl),
          child: const Icon(Icons.alarm_add_rounded),
        ),
        body: GetBuilder<NotificationController>(
          builder: (c) {
            if (c.isLoading && c.notifications.isEmpty && c.reminders.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                // Tab 1: Notifications
                c.notifications.isEmpty
                    ? const Center(child: Text("No notifications yet."))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: c.notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final n = c.notifications[idx];
                          final id = n['id']?.toString() ?? '';
                          final isRead = n['is_read'] == true;
                          return Card(
                            color: isRead ? AppColors.surface : AppColors.primaryContainer,
                            child: ListTile(
                              title: Text(
                                n['title']?.toString() ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(n['message']?.toString() ?? ''),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => c.deleteNotification(id),
                              ),
                              onTap: isRead ? null : () => c.markAsRead(id),
                            ),
                          );
                        },
                      ),

                // Tab 2: Reminders
                c.reminders.isEmpty
                    ? const Center(child: Text("No reminders scheduled. Tap + to create one."))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: c.reminders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final r = c.reminders[idx];
                          final id = r['id']?.toString() ?? '';
                          final status = r['status']?.toString() ?? 'scheduled';
                          return Card(
                            child: ListTile(
                              title: Text(
                                r['title']?.toString() ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text("${r['reminder_type']} · Status: $status"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (status == 'scheduled' || status == 'pending')
                                    IconButton(
                                      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                                      onPressed: () => c.completeReminder(id),
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => c.deleteReminder(id),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                // Tab 3: Preferences
                c.preferences == null
                    ? const Center(child: Text("Sign in to manage notification preferences."))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _prefSwitch(c, 'push_enabled', "Push Notifications"),
                          _prefSwitch(c, 'disease_alerts_enabled', "Disease Detection Alerts"),
                          _prefSwitch(c, 'spray_reminders_enabled', "Spray Reminders"),
                          _prefSwitch(c, 'irrigation_reminders_enabled', "Irrigation Reminders"),
                          _prefSwitch(c, 'fertilizer_reminders_enabled', "Fertilizer Reminders"),
                          _prefSwitch(c, 'crop_tips_enabled', "Crop Care Tips"),
                          _prefSwitch(c, 'report_notifications_enabled', "Report Ready Alerts"),
                        ],
                      ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _prefSwitch(NotificationController ctrl, String key, String label) {
    final val = ctrl.preferences?[key] == true;
    return SwitchListTile(
      title: Text(label),
      value: val,
      activeThumbColor: AppColors.primary,
      onChanged: (next) => ctrl.updatePreferenceField(key, next),
    );
  }

  void _showAddReminderDialog(BuildContext context, NotificationController ctrl) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedType = 'spray_reminder';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text("नवीन स्मरणपत्र (New Reminder)"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                items: const [
                  DropdownMenuItem(value: 'spray_reminder', child: Text("Spray Reminder")),
                  DropdownMenuItem(value: 'irrigation_reminder', child: Text("Irrigation Reminder")),
                  DropdownMenuItem(value: 'fertilizer_reminder', child: Text("Fertilizer Reminder")),
                  DropdownMenuItem(value: 'crop_care', child: Text("Crop Care Inspection")),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => selectedType = v);
                },
              ),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "शीर्षक (Title)"),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: "तपशील (Description)"),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                final ok = await ctrl.createReminder(
                  title: titleCtrl.text.trim().isEmpty ? 'Onion Spray Schedule' : titleCtrl.text,
                  description: descCtrl.text,
                  reminderType: selectedType,
                  scheduledAtLocal: DateTime.now().add(const Duration(hours: 24)),
                  farmId: AppStateService.to().primaryFarmId,
                );
                if (ctx.mounted && ok) Navigator.pop(ctx);
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
