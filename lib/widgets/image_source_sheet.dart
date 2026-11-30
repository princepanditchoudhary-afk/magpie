import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../core/wallet_store.dart';
import 'press_scale.dart';

enum PhotoSheetAction { gallery, camera, remove }

Future<String?> showPickPhotoFlow(
  BuildContext context, {
  required String prefix,
  required bool hasExistingPhoto,
  String? previousPhotoPath,
  required VoidCallback onRemovePhoto,
}) async {
  final action = await showModalBottomSheet<PhotoSheetAction>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Text('Choose Photo', style: AppText.titleMedium()),
              const SizedBox(height: 16),
              _SheetOption(
                icon: Icons.photo_library_rounded,
                color: AppColors.purple,
                bg: AppColors.purpleSoft,
                label: 'Choose from Gallery',
                onTap: () => Navigator.pop(ctx, PhotoSheetAction.gallery),
              ),
              const SizedBox(height: 10),
              _SheetOption(
                icon: Icons.camera_alt_rounded,
                color: AppColors.teal,
                bg: const Color(0xFFE5F5F3),
                label: 'Take Photo',
                onTap: () => Navigator.pop(ctx, PhotoSheetAction.camera),
              ),
              if (hasExistingPhoto) ...[
                const SizedBox(height: 10),
                _SheetOption(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.badgeRed,
                  bg: AppColors.badgeRedSoft,
                  label: 'Remove Photo',
                  onTap: () => Navigator.pop(ctx, PhotoSheetAction.remove),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  if (action == null) return null;
  if (action == PhotoSheetAction.remove) {
    await WalletStore.deleteLocalImage(previousPhotoPath);
    onRemovePhoto();
    return null;
  }

  final source = action == PhotoSheetAction.gallery
      ? ImageSource.gallery
      : ImageSource.camera;
  final saved = await WalletStore.pickAndPersistImage(source, prefix);
  if (saved != null && previousPhotoPath != null && previousPhotoPath != saved) {
    await WalletStore.deleteLocalImage(previousPhotoPath);
  }
  return saved;
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String label;
  final VoidCallback onTap;

  const _SheetOption({
    required this.icon,
    required this.color,
    required this.bg,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: AppText.bodyMedium()),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
