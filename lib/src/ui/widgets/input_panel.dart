import 'dart:io';
import 'dart:math' as AutomatedSize;
import 'package:flutter/material.dart';

// import '../widgets/action_button.dart';
import '../widgets/preview_area.dart';

class InputPanel extends StatelessWidget {
  const InputPanel({
    super.key,
    required this.selectedImage,
    required this.primaryColor,
    required this.isUploading,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.onClearTap,
    required this.onDetectTap,
  });

  final File? selectedImage;
  final Color primaryColor;
  final bool isUploading;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final VoidCallback onClearTap;
  final VoidCallback onDetectTap;

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  onGalleryTap();
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  onCameraTap();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AutomatedSize.min(300, MediaQuery.of(context).size.height * 0.4),
      decoration: BoxDecoration(
        color: Color(0xFFF1EFEA),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // const Text(
          //   'Take a photo or upload one from your gallery',
          //   textAlign: TextAlign.center,
          //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          // ),
          // const SizedBox(height: 24),
          PreviewArea(image: selectedImage, onTap: () => _showPicker(context)),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onClearTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF25C54),
                    foregroundColor: Colors.white,
                    shadowColor: Colors.black.withOpacity(0.5),

                    minimumSize: const Size.fromHeight(40),
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isUploading ? null : onDetectTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.black.withOpacity(0.2),
                    minimumSize: const Size.fromHeight(40),
                  ),
                  icon: const Icon(Icons.search),
                  label: isUploading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Detect'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
