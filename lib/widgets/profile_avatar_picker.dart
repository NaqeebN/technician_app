import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'brand_widgets.dart';

class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    required this.onSelected,
    this.selectedImage,
  });

  final XFile? selectedImage;
  final ValueChanged<XFile> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () async {
            final image = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: 82,
              maxWidth: 1200,
            );
            if (image != null) onSelected(image);
          },
          child: FutureBuilder<Uint8List?>(
            future: selectedImage?.readAsBytes(),
            builder: (context, snapshot) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [BrandColors.orange, BrandColors.teal],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BrandColors.teal.withValues(alpha: 0.2),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white,
                      backgroundImage: snapshot.hasData
                          ? MemoryImage(snapshot.data!)
                          : null,
                      child: snapshot.hasData
                          ? null
                          : Icon(
                              Icons.add_a_photo_rounded,
                              color: scheme.primary,
                              size: 30,
                            ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(5),
                        child: Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        BrandLabel(
          text: selectedImage == null ? 'Profile photo' : selectedImage!.name,
          icon: Icons.image_rounded,
          color: selectedImage == null ? scheme.primary : scheme.secondary,
        ),
      ],
    );
  }
}
