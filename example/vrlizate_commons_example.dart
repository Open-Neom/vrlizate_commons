import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';
import 'package:vrlizate_commons/vrlizate_commons.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

class DemoVrHudController extends VrSintController {
  late final ({Rx<int> raw, FrameThrottledRx<int> ui}) fps =
      createThrottledRx<int>(90);
  final connected = true.obs;

  void onTelemetryBurst(int sampleFps) => batchFrame(() {
    fps.raw.value = sampleFps;
  });
}

void main() {
  // 1. Inicializa traducciones ES/EN y navegación SINT sin Navigator.
  VrTranslationRegistry.ensureBaseLoaded(
    defaultLocale: const Locale('es', 'ES'),
  );
  VrDependencyBinder.ensureNavigationRegistered();

  // 2. Monta la experiencia con tema óptico VR y scope aislado O(1).
  runApp(
    MaterialApp(
      theme: VrTheme.dark(),
      home: VrScope(
        overrides: <SintOverride<dynamic>>[
          SintOverride.value<DemoVrHudController>(DemoVrHudController()),
        ],
        child: Scaffold(
          body: Center(
            child: VrGlassCard(
              child: Builder(
                builder: (context) {
                  final c = VrScope.find<DemoVrHudController>(context);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Obx(
                        () => VrStatusBadge(
                          label:
                              '${VrCommonTranslationKeys.trackingActive.tr} · ${c.fps.ui.value} Hz',
                          active: c.connected.value,
                        ),
                      ),
                      const SizedBox(height: 12),
                      VrHudPill(
                        label: VrCommonTranslationKeys.recenter.tr,
                        icon: Icons.center_focus_strong,
                        onTap: () => c.onTelemetryBurst(120),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
