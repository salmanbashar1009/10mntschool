// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_board_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages notice loading, filtering, in-place expansion, and optimistic reads.

@ProviderFor(NoticeBoardNotifier)
final noticeBoardProvider = NoticeBoardNotifierProvider._();

/// Manages notice loading, filtering, in-place expansion, and optimistic reads.
final class NoticeBoardNotifierProvider
    extends $AsyncNotifierProvider<NoticeBoardNotifier, NoticeBoardState> {
  /// Manages notice loading, filtering, in-place expansion, and optimistic reads.
  NoticeBoardNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'noticeBoardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeBoardNotifierHash();

  @$internal
  @override
  NoticeBoardNotifier create() => NoticeBoardNotifier();
}

String _$noticeBoardNotifierHash() =>
    r'0987c19c9fb335e9feeac2d022308e7a8ca15e2e';

/// Manages notice loading, filtering, in-place expansion, and optimistic reads.

abstract class _$NoticeBoardNotifier extends $AsyncNotifier<NoticeBoardState> {
  FutureOr<NoticeBoardState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NoticeBoardState>, NoticeBoardState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeBoardState>, NoticeBoardState>,
              AsyncValue<NoticeBoardState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
