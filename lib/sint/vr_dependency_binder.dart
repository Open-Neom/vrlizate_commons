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
