import 'dart:ui';

import 'package:sint/sint.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

/// Built-in bilingual (ES/EN) common dictionary for the VRlizate SDK.
class VrCommonsTranslations extends Translations {
  static const Map<String, String> es = <String, String>{
    VrCommonTranslationKeys.ok: 'Aceptar',
    VrCommonTranslationKeys.cancel: 'Cancelar',
    VrCommonTranslationKeys.close: 'Cerrar',
    VrCommonTranslationKeys.back: 'Atrás',
    VrCommonTranslationKeys.home: 'Inicio',
    VrCommonTranslationKeys.retry: 'Reintentar',
    VrCommonTranslationKeys.connect: 'Conectar',
    VrCommonTranslationKeys.disconnect: 'Desconectar',
    VrCommonTranslationKeys.connected: 'Conectado',
    VrCommonTranslationKeys.disconnected: 'Desconectado',
    VrCommonTranslationKeys.connecting: 'Conectando…',
    VrCommonTranslationKeys.calibrate: 'Calibrar',
    VrCommonTranslationKeys.recenter: 'Recentrar',
    VrCommonTranslationKeys.settings: 'Ajustes',
    VrCommonTranslationKeys.loading: 'Cargando…',
    VrCommonTranslationKeys.ready: 'Listo',
    VrCommonTranslationKeys.error: 'Error',
    VrCommonTranslationKeys.save: 'Guardar',
    VrCommonTranslationKeys.reset: 'Reiniciar',
    VrCommonTranslationKeys.search: 'Buscar',
    VrCommonTranslationKeys.noResults: 'Sin resultados',
    VrCommonTranslationKeys.trackingActive: 'Tracking activo',
    VrCommonTranslationKeys.trackingLost: 'Tracking perdido',
    VrCommonTranslationKeys.joystickConnected: 'Control conectado',
    VrCommonTranslationKeys.joystickDisconnected: 'Control desconectado',
    VrCommonTranslationKeys.castActive: 'Proyección Wi-Fi activa',
    VrCommonTranslationKeys.castStopped: 'Proyección detenida',
    VrCommonTranslationKeys.watchPartySynced: 'Watch Party sincronizado',
    VrCommonTranslationKeys.roomPeersCount: '@count personas en la sala',
    VrCommonTranslationKeys.pageOfTotal: 'Página @page de @total',
  };

  static const Map<String, String> en = <String, String>{
    VrCommonTranslationKeys.ok: 'OK',
    VrCommonTranslationKeys.cancel: 'Cancel',
    VrCommonTranslationKeys.close: 'Close',
    VrCommonTranslationKeys.back: 'Back',
    VrCommonTranslationKeys.home: 'Home',
    VrCommonTranslationKeys.retry: 'Retry',
    VrCommonTranslationKeys.connect: 'Connect',
    VrCommonTranslationKeys.disconnect: 'Disconnect',
    VrCommonTranslationKeys.connected: 'Connected',
    VrCommonTranslationKeys.disconnected: 'Disconnected',
    VrCommonTranslationKeys.connecting: 'Connecting…',
    VrCommonTranslationKeys.calibrate: 'Calibrate',
    VrCommonTranslationKeys.recenter: 'Recenter',
    VrCommonTranslationKeys.settings: 'Settings',
    VrCommonTranslationKeys.loading: 'Loading…',
    VrCommonTranslationKeys.ready: 'Ready',
    VrCommonTranslationKeys.error: 'Error',
    VrCommonTranslationKeys.save: 'Save',
    VrCommonTranslationKeys.reset: 'Reset',
    VrCommonTranslationKeys.search: 'Search',
    VrCommonTranslationKeys.noResults: 'No results',
    VrCommonTranslationKeys.trackingActive: 'Tracking active',
    VrCommonTranslationKeys.trackingLost: 'Tracking lost',
    VrCommonTranslationKeys.joystickConnected: 'Controller connected',
    VrCommonTranslationKeys.joystickDisconnected: 'Controller disconnected',
    VrCommonTranslationKeys.castActive: 'Wi-Fi Cast active',
    VrCommonTranslationKeys.castStopped: 'Cast stopped',
    VrCommonTranslationKeys.watchPartySynced: 'Watch Party synced',
    VrCommonTranslationKeys.roomPeersCount: '@count peers in room',
    VrCommonTranslationKeys.pageOfTotal: 'Page @page of @total',
  };

  @override
  Map<String, Map<String, String>> get keys => <String, Map<String, String>>{
    'es': es,
    'es_ES': es,
    'es_MX': es,
    'en': en,
    'en_US': en,
  };
}

/// Central SINT translation coordinator for all VRlizate SDK packages.
///
/// Allows each SDK module (`vrlizate_joystick`, `vrlizate_home`, `vrlizate_scene`,
/// `vrlizate_tracking`, etc.) to merge its own ES/EN maps safely without
/// clobbering host app translations.
abstract final class VrTranslationRegistry {
  static final Set<String> _registeredModules = <String>{};

  /// Ensures the base VRlizate ES/EN dictionary is merged into SINT.
  static void ensureBaseLoaded({Locale? defaultLocale}) {
    if (_registeredModules.add('vrlizate_commons')) {
      Sint.appendTranslations(VrCommonsTranslations().keys);
    }
    Sint.fallbackLocale ??= const Locale('es', 'ES');
    if (defaultLocale != null && Sint.locale == null) {
      Sint.locale = defaultLocale;
    }
  }

  /// Registers a module's ES and EN translation maps once (idempotent).
  static void registerModule({
    required String moduleId,
    required Map<String, String> es,
    required Map<String, String> en,
  }) {
    ensureBaseLoaded();
    if (!_registeredModules.add(moduleId)) return;
    Sint.appendTranslations(<String, Map<String, String>>{
      'es': es,
      'es_ES': es,
      'es_MX': es,
      'en': en,
      'en_US': en,
    });
  }

  /// Registers a deferred per-locale loader backed by `Sint.registerLazyTranslations`.
  static void registerLazyLocale(
    String localeTag,
    Future<Map<String, String>> Function() loader,
  ) {
    Sint.registerLazyTranslations(localeTag, loader);
  }

  /// Switches active VRlizate locale reactively without reassembling the app.
  static Future<void> setLocale(Locale locale) async {
    ensureBaseLoaded();
    await Sint.updateLocale(locale);
  }

  /// Clears module tracking markers (useful in isolated unit tests).
  static void resetForTesting() {
    _registeredModules.clear();
  }
}
