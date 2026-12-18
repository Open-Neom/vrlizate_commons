# vrlizate_commons

> **Capa 2 (Flutter + SINT `^2.4.0`) del VRlizate SDK** — Base reactiva VSync de alto rendimiento (`VrSintController` / `VrSintService` + `FrameThrottledRx`), inyección de contratos (`VrDependencyBinder`, `VrScope`), navegación sin `Navigator.` (`VrSintNavigationService`), diseño óptico VR (`VrPalette`, `VrTheme`, widgets HUD) y traducciones ES/EN (`VrTranslationRegistry`).

![Arquitectura de vrlizate_commons](doc/overview.png)

## Qué resuelve `vrlizate_commons`

- **S — State (60–120 Hz sin jank):** `VrSintController` y `VrSintService` exponen `batchFrame(...)` (`Sint.frameBatch`) y `createThrottledRx(...)` (`FrameThrottledRx`) para agrupar telemetría de pose, joystick, BLE y vMudras a 1 flush por VSync.
- **I — Injection (contratos de `vrlizate_core`):** `VrDependencyBinder` (`Bind.contract` / `Sint.find`) y `VrScope` (`SintScope` en profundidad $O(1)$) desacoplan todos los módulos y garantizan `onClose()` al salir de un mundo VR.
- **N — Navigation (cero `Navigator.`):** `VrSintNavigationService` implementa `VrNavigationService` de `vrlizate_core` con `Sint.toNamed`, `Sint.pop` y `Sint.maybePop` (funciona tanto en `SintApp` como en `MaterialApp`).
- **T — Translation (ES/EN en vivo):** `VrTranslationRegistry` carga y mezcla diccionarios por módulo sobre `Sint.appendTranslations` / `Sint.registerLazyTranslations`.
- **UI Óptica VR compartida:** `VrPalette`, `VrTheme.dark()`, `VrGlassCard`, `VrStatusBadge`, `VrHudPill` y `VrSintDialogs`.

## Instalación

```yaml
dependencies:
  vrlizate_commons: ^1.0.0
  vrlizate_core: ^1.0.0
  sint: ^2.4.0
```

## Uso rápido en apps `.vrlz`, `.vrlw` o hosts Flutter

```dart
VrTranslationRegistry.ensureBaseLoaded();
VrDependencyBinder.ensureNavigationRegistered();
VrDependencyBinder.putContract<VrPhysicsService, PhysicsWorld>(PhysicsWorld());
```

## Licencia

Apache-2.0 — Open Neom.
