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
    r'2ecb310fecb691411af39a23e4e5e14c73e74652';

/// Manages notice loading, filtering, in-place expansion, and optimistic reads.

abstract class _$NoticeBoardNotifier extends $AsyncNotifier<NoticeBoardState> {
  FutureOr<NoticeBoardState> build();
  @$mustCallSuper
  @override
  void runBuild() {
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
    element.handleCreate(ref, build);
  }
}
