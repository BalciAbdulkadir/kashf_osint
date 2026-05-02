// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'threat_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$pwnedNotifierHash() => r'0826abf1b71635744fb14f5b3c8561c303e33dce';

/// See also [PwnedNotifier].
@ProviderFor(PwnedNotifier)
final pwnedNotifierProvider =
    AutoDisposeNotifierProvider<
      PwnedNotifier,
      AsyncValue<PwnedEntity?>
    >.internal(
      PwnedNotifier.new,
      name: r'pwnedNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$pwnedNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PwnedNotifier = AutoDisposeNotifier<AsyncValue<PwnedEntity?>>;
String _$malwareNotifierHash() => r'9e17ed68e15e5566688255b1916a472a4c256945';

/// See also [MalwareNotifier].
@ProviderFor(MalwareNotifier)
final malwareNotifierProvider =
    AutoDisposeNotifierProvider<
      MalwareNotifier,
      AsyncValue<MalwareEntity?>
    >.internal(
      MalwareNotifier.new,
      name: r'malwareNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$malwareNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$MalwareNotifier = AutoDisposeNotifier<AsyncValue<MalwareEntity?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
