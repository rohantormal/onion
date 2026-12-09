import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/navigation/app_routes.dart';
import '../controller/scan_controller.dart';
import '../widget/camera_viewfinder_widget.dart';

class ScanCameraScreen extends StatefulWidget {
  const ScanCameraScreen({super.key});

  @override
  State<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

class _ScanCameraScreenState extends State<ScanCameraScreen> {
  late ScanController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ScanController>()
        ? Get.find<ScanController>()
        : Get.put(ScanController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.isCameraInitialized && !controller.isCameraLoading) {
        controller.initCamera();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GetBuilder<ScanController>(
          builder: (ctrl) {
            return Stack(
              children: [
                // Viewfinder Feed
                const CameraViewfinderWidget(),

                // Top Controls (Close & Flash)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.whiteColor,
                          size: 28,
                        ),
                      ),
                      IconButton(
                        onPressed: ctrl.toggleFlash,
                        icon: Icon(
                          ctrl.isFlashOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          color: ctrl.isFlashOn
                              ? Colors.amberAccent
                              : AppColors.whiteColor,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),

                // Top Status / Trigger Button
                Positioned(
                  top: 76,
                  left: 20,
                  right: 20,
                  child: Center(
                    child: ctrl.isCameraInitialized
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.greenAccent, width: 1.5),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.videocam_rounded, color: Colors.greenAccent, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  "कॅमेरा सुरू आहे · पान बॉक्समध्ये धरा",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () async {
                              if (!ctrl.isCameraInitialized) {
                                await ctrl.initCamera();
                              } else {
                                final ok = await ctrl.captureFromCamera();
                                if (ok && context.mounted) {
                                  context.go(AppRoutes.imagePreview);
                                }
                              }
                            },
                            icon: Icon(
                              ctrl.isCameraLoading ? Icons.hourglass_top_rounded : Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: Text(
                              ctrl.isCameraLoading ? "कॅमेरा सुरू होत आहे..." : "कॅमेरा सुरू करा / Take Photo",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary.withValues(alpha: 0.9),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),
                  ),
                ),

                // Bottom Camera Controls
                Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ctrl.capturedFile != null
                            ? "निवडला: ${ctrl.capturedImageName}"
                            : ctrl.isCameraInitialized
                                ? "फोटो काढण्यासाठी पांढऱ्या बटणावर दाबा"
                                : "कॅमेरा किंवा गॅलरीमधून पाण्याचा फोटो निवडा",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Gallery Picker (गॅलरी / फाईल निवडा)
                          InkWell(
                            onTap: () async {
                              final ok = await ctrl.pickFromGallery();
                              if (ok && context.mounted) {
                                context.go(AppRoutes.imagePreview);
                              }
                            },
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white38),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.photo_library_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Shutter Button (Capture from Live Camera or open camera)
                          GestureDetector(
                            onTap: () async {
                              final ok = await ctrl.captureFromCamera();
                              if (ok && context.mounted) {
                                context.go(AppRoutes.imagePreview);
                              }
                            },
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 16,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: AppColors.primary,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Quick Sample / Re-init
                          InkWell(
                            onTap: () async {
                              if (!ctrl.isCameraInitialized) {
                                await ctrl.initCamera();
                              } else {
                                context.go(AppRoutes.imagePreview);
                              }
                            },
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white38),
                              ),
                              child: Icon(
                                ctrl.isCameraInitialized
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.refresh_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
