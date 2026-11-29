// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ilovaning yagona `GoRouter` obyekti.
//
// Nega global `final router = GoRouter(...)` emas, Riverpod provider?
//   1) Testlarda har bir `ProviderScope` o'z routerini oladi, testlar
//      bir-biriga ta'sir qilmaydi (global o'zgaruvchi state'ni saqlab qoladi).
//   2) 10-darsda auth holatiga qarab `redirect` qilish uchun router boshqa
//      provider'larni (masalan, `authProvider`) o'qiy oladi.
//
// 6-darsda generator uslubiga o'tkazildi: `@Riverpod` funksiyadan
// `routerProvider` generatsiya qilinadi (nomi o'zgarmadi).

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// Ilovaning yagona `GoRouter` obyekti.
//
// Nega global `final router = GoRouter(...)` emas, Riverpod provider?
//   1) Testlarda har bir `ProviderScope` o'z routerini oladi, testlar
//      bir-biriga ta'sir qilmaydi (global o'zgaruvchi state'ni saqlab qoladi).
//   2) 10-darsda auth holatiga qarab `redirect` qilish uchun router boshqa
//      provider'larni (masalan, `authProvider`) o'qiy oladi.
//
// 6-darsda generator uslubiga o'tkazildi: `@Riverpod` funksiyadan
// `routerProvider` generatsiya qilinadi (nomi o'zgarmadi).

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Ilovaning yagona `GoRouter` obyekti.
  //
  // Nega global `final router = GoRouter(...)` emas, Riverpod provider?
  //   1) Testlarda har bir `ProviderScope` o'z routerini oladi, testlar
  //      bir-biriga ta'sir qilmaydi (global o'zgaruvchi state'ni saqlab qoladi).
  //   2) 10-darsda auth holatiga qarab `redirect` qilish uchun router boshqa
  //      provider'larni (masalan, `authProvider`) o'qiy oladi.
  //
  // 6-darsda generator uslubiga o'tkazildi: `@Riverpod` funksiyadan
  // `routerProvider` generatsiya qilinadi (nomi o'zgarmadi).
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'c2389632df8f37f89114e848248e6c2b9e94ec7c';
