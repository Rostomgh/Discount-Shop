part of 'onboarding_cubit.dart';

@freezed
sealed class OnboardingState with _$OnboardingState {
  const factory OnboardingState.initial() = OnboardingInitial;
  const factory OnboardingState.loading() = OnboardingLoading;
  const factory OnboardingState.loaded(OnboardingModel onboarding) =
      OnboardingLoaded;

  /// Usually an ApiException.
  const factory OnboardingState.error(Object error) = OnboardingError;
}
