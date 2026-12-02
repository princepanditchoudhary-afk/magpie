import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../core/wallet_store.dart';

enum PhotoSheetAction { gallery, camera, remove }

Future<String?> showPickPhotoFlow(
  BuildContext context, {
  required String prefix,
  required bool hasExistingPhoto,
  String? previousPhotoPath,
  required VoidCallback onRemovePhoto,
}) async {
  HapticFeedback.lightImpact();
  final action = await showCupertinoModalPopup<PhotoSheetAction>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: const Text('Choose Photo'),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx, PhotoSheetAction.gallery),
          child: const Text('Choose from Library'),
        ),
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx, PhotoSheetAction.camera),
          child: const Text('Take Photo'),
        ),
        if (hasExistingPhoto)
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, PhotoSheetAction.remove),
            child: const Text('Remove Photo'),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('Cancel'),
      ),
    ),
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
