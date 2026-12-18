import 'package:flutter/widgets.dart';
import 'package:sint/sint.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

/// Standard dependency-inversion helper for VRlizate SDK and `.vrlz`/`.vrlw`
/// hosts using SINT's contract-first registry (`Bind.contract` / `Sint.find`).
///
/// Packages depend only on abstract contracts in `vrlizate_core`, while the
/// host registers concrete implementations once during bootstrap.
abstract final class VrDependencyBinder {
  /// Eagerly registers [implementation] under its `vrlizate_core` [TContract]
  /// interface (and concrete type [TImpl]).
  static TImpl putContract<TContract, TImpl extends TContract>(
    TImpl implementation, {
    String? tag,
    bool permanent = true,
  }) {
    Sint.putContract<TContract, TImpl>(
      implementation,
      tag: tag,
      permanent: permanent,
    );
    return implementation;
  }

  /// Lazily binds a [TContract] to [builder] with optional `fenix` auto-recreation.
  static void lazyContract<TContract, TImpl extends TContract>(
    TImpl Function() builder, {
    String? tag,
    bool fenix = true,
    bool permanent = false,
  }) {
    Bind.contract<TContract, TImpl>(
      builder,
      tag: tag,
      fenix: fenix,
      permanent: permanent,
    );
  }

  /// Resolves a registered contract or returns `null` when no implementation
  /// has been bound by the host.
  static TContract? findOrNull<TContract>({String? tag}) {
    if (!Sint.isRegistered<TContract>(tag: tag)) return null;
    return Sint.find<TContract>(tag: tag);
  }

  /// Resolves a registered contract, throwing if the host forgot to bind it.
  static TContract find<TContract>({String? tag}) =>
      Sint.find<TContract>(tag: tag);

  /// Registers [VrSintNavigationService] as the default [VrNavigationService]
  /// if no custom host implementation is bound yet.
  static VrNavigationService ensureNavigationRegistered() {
    if (Sint.isRegistered<VrNavigationService>()) {
      return Sint.find<VrNavigationService>();
    }
    return putContract<VrNavigationService, VrSintNavigationService>(
      const VrSintNavigationService(),
      permanent: true,
    );
  }
}

/// Scoped `SintController` slot backing [VrScopedProvider].
///
/// Holds a reactive [Rx] value and notifies SINT's [MultiBinder] (`InheritedModel<Type>`)
/// granularly only when [value] changes according to [equals].
class VrScopedSlot<T> extends SintController {
  VrScopedSlot(T initialValue, {this.equals})
    : _rx = Rx<T>(initialValue);

  final Rx<T> _rx;
  final bool Function(T a, T b)? equals;

  /// Reactive SINT handle for surgical `Obx` / `ObxSelect` consumers.
  Rx<T> get rx => _rx;

  /// Current non-subscribing value.
  T get value => _rx.peek;

  /// Updates the scoped value and notifies only `MultiBinder` dependents
  /// subscribed to `VrScopedSlot<T>`.
  void setValue(T next) {
    final current = _rx.peek;
    final same = equals != null ? equals!(current, next) : current == next;
    if (same) return;
    _rx.value = next;
    update();
  }
}

/// Zero-`InheritedWidget` scoped dependency provider powered by SINT's
/// `MultiBinder` ($O(1)$ granular per-`Type` notification) and `SintController`.
///
/// Replaces bespoke `InheritedWidget` subclasses across the VRlizate SDK while
/// keeping `didChangeDependencies()` parity (`rebuild: true`), non-subscribing
/// `read<T>(context)`, and reactive `Obx` access via `rxOf<T>(context)`.
class VrScopedProvider<T> extends StatefulWidget {
  const VrScopedProvider({
    super.key,
    required this.value,
    required this.child,
    this.equals,
    this.tag,
  });

  final T value;
  final Widget child;
  final bool Function(T a, T b)? equals;
  final String? tag;

  /// Resolves the nearest ancestor scoped value of type [T] via SINT's
  /// [MultiBinder], subscribing [context] granularly when [rebuild] is `true`.
  static T? maybeOf<T>(
    BuildContext context, {
    bool rebuild = true,
    String? tag,
  }) => MultiBinder.resolveOrNull<VrScopedSlot<T>>(
    context,
    rebuild: rebuild,
    tag: tag,
  )?.value;

  /// Non-subscribing $O(1)$ lookup (never registers a widget rebuild dependency).
  static T? read<T>(BuildContext context, {String? tag}) =>
      maybeOf<T>(context, rebuild: false, tag: tag);

  /// Returns the reactive `Rx<T>` for fine-grained `Obx` / `ObxSelect` widgets.
  static Rx<T>? rxOf<T>(BuildContext context, {String? tag}) =>
      MultiBinder.resolveOrNull<VrScopedSlot<T>>(
        context,
        rebuild: false,
        tag: tag,
      )?.rx;

  @override
  State<VrScopedProvider<T>> createState() => _VrScopedProviderState<T>();
}

class _VrScopedProviderState<T> extends State<VrScopedProvider<T>> {
  late final VrScopedSlot<T> _slot = VrScopedSlot<T>(
    widget.value,
    equals: widget.equals,
  );

  @override
  void didUpdateWidget(covariant VrScopedProvider<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _slot.setValue(widget.value);
  }

  @override
  void dispose() {
    _slot.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBinder(
      binds: <Bind<dynamic>>[
        Bind<VrScopedSlot<T>>.builder(
          init: () => _slot,
          global: false,
          autoRemove: false,
          tag: widget.tag,
        ),
      ],
      child: widget.child,
    );
  }
}

/// Single-element VR dependency scope built on top of `SintScope`.
///
/// Replaces deep stacks of nested `InheritedWidget`s in stereoscopic trees
/// while automatically calling `onClose()` on scoped controllers/services.
class VrScope extends StatelessWidget {
  const VrScope({
    super.key,
    required this.overrides,
    required this.child,
  });

  final List<SintOverride<dynamic>> overrides;
  final Widget child;

  /// Resolves [T] from the nearest ancestor [VrScope] / [SintScope], falling
  /// back to SINT's global registry when not overridden.
  static T find<T>(BuildContext context, {String? tag}) =>
      SintScope.find<T>(context, tag: tag);

  @override
  Widget build(BuildContext context) {
    return SintScope(overrides: overrides, child: child);
  }
}

/// Default `Navigator`-free implementation of [VrNavigationService] backed by
/// SINT (`Sint.toNamed`, `Sint.offNamed`, `Sint.pop`, `Sint.maybePop`, `Sint.back`).
///
/// Works seamlessly inside both `SintApp` and standard `MaterialApp`/`CupertinoApp`
/// thanks to SINT's `resolveNavigator` fallback.
class VrSintNavigationService implements VrNavigationService {
  const VrSintNavigationService();

  @override
  Future<T?>? toNamed<T>(String routeName, {Object? arguments}) =>
      Sint.toNamed<T>(routeName, arguments: arguments);

  @override
  Future<T?>? offNamed<T>(String routeName, {Object? arguments}) =>
      Sint.offNamed<T>(routeName, arguments: arguments);

  @override
  void pop<T>([T? result]) => Sint.pop<T>(result);

  @override
  Future<bool> maybePop<T>([T? result]) => Sint.maybePop<T>(result);

  @override
  bool canPop() => Sint.canPop;

  @override
  void back<T>({T? result}) => Sint.back<T>(result: result);
}
