import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

import '../i18n/vr_commons_translations.dart';
import 'vr_palette.dart';

/// Navigator-free dialog and notification helpers powered by SINT (`Sint.pop`,
/// `Sint.dialog`, `Sint.snackbar`).
abstract final class VrSintDialogs {
  /// Dismisses the active dialog or bottom sheet via `Sint.pop` without
  /// touching `Navigator.of(context)`.
  static void dismiss<T>([T? result]) => Sint.pop<T>(result);

  /// Displays a VR-styled confirmation dialog and returns `true` if confirmed.
  static Future<bool> showConfirm({
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
  }) async {
    VrTranslationRegistry.ensureBaseLoaded();
    final result = await Sint.dialog<bool>(
      AlertDialog(
        backgroundColor: VrPalette.surface,
        title: Text(title, style: const TextStyle(color: VrPalette.textPrimary)),
        content: Text(
          message,
          style: const TextStyle(color: VrPalette.textSecondary),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Sint.pop<bool>(false),
            child: Text(cancelLabel ?? VrCommonTranslationKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () => Sint.pop<bool>(true),
            child: Text(confirmLabel ?? VrCommonTranslationKeys.ok.tr),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Displays a non-blocking SINT toast/snackbar styled for VR HUD visibility.
  static void showNotice(String title, String message) {
    Sint.snackbar(
      title,
      message,
      backgroundColor: VrPalette.surfaceElevated.withValues(alpha: 0.94),
      colorText: VrPalette.textPrimary,
      snackPosition: SnackPosition.top,
      margin: const EdgeInsets.all(12),
    );
  }
}
