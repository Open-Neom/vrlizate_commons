import 'package:flutter/foundation.dart';
import 'package:sint/sint.dart';

/// Base SINT controller tailored for 60–120 Hz VR/AR experiences and HUDs.
///
/// Wraps SINT 2.4's `Sint.frameBatch` and `frameThrottled` primitives so
/// high-frequency telemetry (head poses, joystick sticks, BLE packets, vMudras)
/// coalesces to at most one UI flush per VSync frame with automatic teardown.
abstract class VrSintController extends SintController {
  /// Executes [action] inside a VSync-aligned `Sint.frameBatch` block so
  /// multiple reactive writes trigger a single UI notification per frame.
  T batchFrame<T>(T Function() action) => Sint.frameBatch(action);

  /// Creates a paired raw [Rx] signal and VSync-coalesced [FrameThrottledRx]
  /// view that is automatically disposed when this controller closes.
  ({Rx<T> raw, FrameThrottledRx<T> ui}) createThrottledRx<T>(T initialValue) {
    final raw = Rx<T>(initialValue);
    final ui = frameThrottled(raw);
    return (raw: raw, ui: ui);
  }
}

/// Base long-lived SINT service for VR hardware, networking, tracking, and
/// streaming sessions (`SintService` with SINT 2.4's zero-Stream workers).
abstract class VrSintService extends SintService {
  /// Coalesces high-rate hardware/network callbacks into a single VSync flush.
  T batchFrame<T>(T Function() action) => Sint.frameBatch(action);

  /// Creates a paired raw [Rx] signal and VSync-coalesced [FrameThrottledRx]
  /// view automatically disposed in `onClose()`.
  ({Rx<T> raw, FrameThrottledRx<T> ui}) createThrottledRx<T>(T initialValue) {
    final raw = Rx<T>(initialValue);
    final ui = frameThrottled(raw);
    return (raw: raw, ui: ui);
  }

  /// Convenience guard for emitting a batched state update only while active.
  @protected
  void emitFrame(VoidCallback mutate) {
    if (isClosed) return;
    Sint.frameBatch(mutate);
  }
}

/// Drop-in SINT VSync reactivity mixin for existing [ChangeNotifier]-based VR
/// services and controllers across the SDK.
///
/// Bridges legacy `ChangeNotifier` listeners with SINT 2.4's `Sint.frameBatch`
/// and `FrameThrottledRx<int>` (`uiRevision`), allowing UI widgets to migrate
/// incrementally to fine-grained `Obx` / `ObxSelect` without breaking legacy
/// `ListenableBuilder` callers.
mixin VrSintReactiveMixin on ChangeNotifier {
  final RxInt _rxRevision = 0.obs;
  FrameThrottledRx<int>? _uiRevision;
  bool _reactiveDisposed = false;

  /// Raw synchronous revision counter incremented on every state change.
  RxInt get rxRevision => _rxRevision;

  /// VSync-throttled revision signal coalescing 60–256 Hz bursts into at most
  /// one `Obx` rebuild per display frame.
  FrameThrottledRx<int> get uiRevision =>
      _uiRevision ??= FrameThrottledRx<int>(_rxRevision);

  /// Emits both a VSync-batched SINT reactive tick and a standard
  /// [notifyListeners] broadcast.
  @protected
  void notifySintFrame() => notifyListeners();

  @override
  void notifyListeners() {
    if (!_reactiveDisposed) {
      Sint.frameBatch(() {
        _rxRevision.value = _rxRevision.peek + 1;
      });
    }
    super.notifyListeners();
  }

  /// Releases the VSync-throttled reactive handle. Automatically invoked by
  /// [dispose].
  @protected
  void disposeSintReactive() {
    if (_reactiveDisposed) return;
    _reactiveDisposed = true;
    _uiRevision?.dispose();
    _uiRevision = null;
  }

  @override
  void dispose() {
    disposeSintReactive();
    super.dispose();
  }
}
