import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/scan_controller.dart';

class CameraViewfinderWidget extends StatelessWidget {
  const CameraViewfinderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final guideText = lang == AppStrings.langMr
        ? "रोगट पान येथे धरा"
        : lang == AppStrings.langHi
            ? "संक्रमित पत्ता यहां रखें"
            : "Place infected leaf here";

    return GetBuilder<ScanController>(
      builder: (controller) {
        return Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            // Real Live Camera Feed or fallback
            _buildCameraFeed(context, controller),

            // Scanning Target Bounding Box
            Center(
              child: Container(
                width: 260,
                height: 290,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2.0),
                ),
                child: Stack(
                  children: [
                    // Corner brackets
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.amberAccent, width: 3.5),
                            left: BorderSide(color: Colors.amberAccent, width: 3.5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.amberAccent, width: 3.5),
                            right: BorderSide(color: Colors.amberAccent, width: 3.5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.amberAccent, width: 3.5),
                            left: BorderSide(color: Colors.amberAccent, width: 3.5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.amberAccent, width: 3.5),
                            right: BorderSide(color: Colors.amberAccent, width: 3.5),
                          ),
                        ),
                      ),
                    ),

                    // Leaf positioning guide text
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          guideText,
                          style: AppTextStyle.caption.copyWith(
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCameraFeed(BuildContext context, ScanController controller) {
    if (controller.isCameraLoading) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                "कॅमेरा सुरू होत आहे...",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.isCameraInitialized && controller.cameraController != null) {
      final camera = controller.cameraController!;
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: camera.value.previewSize?.height ?? 640,
            height: camera.value.previewSize?.width ?? 480,
            child: CameraPreview(camera),
          ),
        ),
      );
    }

    // Fallback UI if camera hardware fails or permission is denied
    return Container(
      color: const Color(0xFF1B5E20),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt_outlined, color: Colors.white70, size: 56),
              const SizedBox(height: 16),
              Text(
                controller.cameraError != null
                    ? "कॅमेरा सुरू होऊ शकला नाही\n(${controller.cameraError})"
                    : "कॅमेरा शोधत आहे...",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => controller.initCamera(),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text("कॅमेरा पुन्हा सुरू करा"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
