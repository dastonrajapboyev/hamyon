// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_feed_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeFeed)
final homeFeedProvider = HomeFeedProvider._();

final class HomeFeedProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DayGroup>>,
          AsyncValue<List<DayGroup>>,
          AsyncValue<List<DayGroup>>
        >
    with $Provider<AsyncValue<List<DayGroup>>> {
  HomeFeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeFeedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeFeedHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<DayGroup>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<DayGroup>> create(Ref ref) {
    return homeFeed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<DayGroup>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<DayGroup>>>(value),
    );
  }
}

String _$homeFeedHash() => r'7dc3fb6757086e5711d536d6d760ad7ee21edcfb';
