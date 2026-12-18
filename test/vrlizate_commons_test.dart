import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';
import 'package:vrlizate_commons/vrlizate_commons.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

class _TestTelemetryController extends VrSintController {
  late final ({Rx<int> raw, FrameThrottledRx<int> ui}) hz =
      createThrottledRx<int>(60);

  void pushSample(int value) => batchFrame(() {
    hz.raw.value = value;
  });
}

void main() {
  setUp(() {
    Sint.reset();
    VrTranslationRegistry.resetForTesting();
  });

  test('VrTranslationRegistry switches reactively between ES and EN', () async {
    VrTranslationRegistry.ensureBaseLoaded(
      defaultLocale: const Locale('es', 'ES'),
    );
    expect(VrCommonTranslationKeys.connect.tr, 'Conectar');
    expect(
      VrCommonTranslationKeys.pageOfTotal.trParams({'page': '2', 'total': '10'}),
      'Página 2 de 10',
    );

    await VrTranslationRegistry.setLocale(const Locale('en', 'US'));
    expect(VrCommonTranslationKeys.connect.tr, 'Connect');
    expect(
      VrCommonTranslationKeys.pageOfTotal.trParams({'page': '2', 'total': '10'}),
      'Page 2 of 10',
    );
  });

  test('VrDependencyBinder binds and resolves vrlizate_core contracts', () {
    final nav = VrDependencyBinder.ensureNavigationRegistered();
    expect(nav, isA<VrSintNavigationService>());
    expect(VrDependencyBinder.find<VrNavigationService>(), same(nav));
  });

  testWidgets('VrSintController + VrScope + HUD widgets render cleanly', (
    tester,
  ) async {
    final controller = _TestTelemetryController();
    await tester.pumpWidget(
      MaterialApp(
        theme: VrTheme.dark(),
        home: VrScope(
          overrides: <SintOverride<dynamic>>[
            SintOverride.value<_TestTelemetryController>(controller),
          ],
          child: Scaffold(
            body: VrGlassCard(
              child: Builder(
                builder: (context) {
                  final scoped = VrScope.find<_TestTelemetryController>(context);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Obx(
                        () => VrStatusBadge(
                          label: '${scoped.hz.ui.value} Hz',
                          active: true,
                        ),
                      ),
                      VrHudPill(
                        label: 'Boost',
                        onTap: () => scoped.pushSample(120),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('60 Hz'), findsOneWidget);
    await tester.tap(find.text('Boost'));
    await tester.pump();
    expect(find.text('120 Hz'), findsOneWidget);
  });
}
