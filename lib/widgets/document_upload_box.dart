import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'brand_widgets.dart';

class DocumentUploadBox extends StatelessWidget {
  const DocumentUploadBox({
    super.key,
    required this.onSelected,
    this.selectedFile,
  });

  final PlatformFile? selectedFile;
  final ValueChanged<PlatformFile> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasFile = selectedFile != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () async {
          final result = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
            withData: true,
          );
          final file = result?.files.single;
          if (file != null) onSelected(file);
        },
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: hasFile
                  ? scheme.primary.withValues(alpha: 0.42)
                  : BrandColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: BrandColors.ink.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              BrandIconTile(
                icon: hasFile
                    ? Icons.check_circle_rounded
                    : Icons.upload_file_rounded,
                color: hasFile ? scheme.primary : BrandColors.orange,
                size: 22,
                padding: 9,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasFile ? 'Document attached' : 'Verification document',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: hasFile
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasFile ? selectedFile!.name : 'PDF, PNG, JPG, or JPEG',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
