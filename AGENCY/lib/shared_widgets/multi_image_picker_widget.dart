import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants.dart';

class MultiImagePickerWidget extends StatefulWidget {
  final List<dynamic> selectedImages; // Can be File or String (URL)
  final Function(List<dynamic>) onImagesChanged;
  final int maxImages;

  const MultiImagePickerWidget({
    super.key,
    required this.selectedImages,
    required this.onImagesChanged,
    this.maxImages = 10,
  });

  @override
  State<MultiImagePickerWidget> createState() => _MultiImagePickerWidgetState();
}

class _MultiImagePickerWidgetState extends State<MultiImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    // Skip permission check on MacOS as it's handled by system picker
    if (!Platform.isMacOS) {
      // Check permissions
      var status = await Permission.photos.status;
      if (status.isDenied) {
        status = await Permission.photos.request();
        if (status.isDenied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gallery permission is required')),
            );
          }
          return;
        }
      }
      
      // For Android 13+
      if (await Permission.photos.isPermanentlyDenied) {
         openAppSettings();
         return;
      }
    }

    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        limit: widget.maxImages - widget.selectedImages.length,
      );

      if (pickedFiles.isNotEmpty) {
        final newImages = pickedFiles.map((xFile) => File(xFile.path)).toList();
        final updatedList = [...widget.selectedImages, ...newImages];
        
        // Enforce limit
        if (updatedList.length > widget.maxImages) {
           widget.onImagesChanged(updatedList.sublist(0, widget.maxImages));
           if(mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Maximum ${widget.maxImages} images allowed')),
              );
           }
        } else {
           widget.onImagesChanged(updatedList);
        }
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  void _removeImage(int index) {
    final updatedList = List<dynamic>.from(widget.selectedImages)..removeAt(index);
    widget.onImagesChanged(updatedList);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.selectedImages.isNotEmpty)
          Container(
            height: 120,
            margin: const EdgeInsets.only(bottom: 16),
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.selectedImages.length,
              onReorder: (oldIndex, newIndex) {
                 if (oldIndex < newIndex) {
                  newIndex -= 1;
                }
                final List<dynamic> updatedList = List.from(widget.selectedImages);
                final item = updatedList.removeAt(oldIndex);
                updatedList.insert(newIndex, item);
                widget.onImagesChanged(updatedList);
              },
              itemBuilder: (context, index) {
                final isMain = index == 0;
                final imageItem = widget.selectedImages[index];
                
                return Container(
                  key: ValueKey(imageItem is File ? imageItem.path : imageItem),
                  width: 100,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: isMain ? Border.all(color: AppColors.primary, width: 2) : null,
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: imageItem is File 
                            ? Image.file(
                                imageItem,
                                width: 100,
                                height: 120,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                imageItem.toString(),
                                width: 100,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 100,
                                    height: 120,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.broken_image, color: Colors.grey),
                                  );
                                },
                              ),
                      ),
                      if (isMain)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            color: AppColors.primary.withOpacity(0.8),
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: const Text(
                              'MAIN',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        
        if (widget.selectedImages.length < widget.maxImages)
          InkWell(
            onTap: _pickImages,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Add Images',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
        if (widget.selectedImages.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              'Tip: Drag images to reorder. The first image will be the main cover.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}
