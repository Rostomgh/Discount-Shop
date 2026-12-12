part of 'support_cubit.dart';

@freezed
sealed class SupportState with _$SupportState {
  const factory SupportState.initial() = SupportInitial;
  const factory SupportState.loading() = SupportLoading;

  /// [total] counts the messages of every page.
  const factory SupportState.loaded({
    required List<SupportRequestModel> requests,
    required int page,
    required bool hasMore,
    required int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,
  }) = SupportLoaded;

  /// Usually an ApiException.
  const factory SupportState.error(Object error) = SupportError;
}
