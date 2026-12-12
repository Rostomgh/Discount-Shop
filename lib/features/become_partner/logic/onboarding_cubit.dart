import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/become_partner_repository.dart';
import '../model/onboarding_model.dart';
import '../model/store_application_model.dart';

part 'onboarding_state.dart';
part 'onboarding_cubit.freezed.dart';

/// Where an account without a store stands: its business application, and
/// whether a store gave it access. Created with the onboarding page, which
/// NavigationScreen shows while the account has no store.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState.initial());

  final BecomePartnerRepository _repository;

  Future<void> load() async {
    if (state is OnboardingLoading) return;
    emit(const OnboardingState.loading());
    try {
      final onboarding = await _repository.onboarding();
      if (!isClosed) emit(OnboardingState.loaded(onboarding));
    } catch (e) {
      debugPrint('Loading the store onboarding failed: $e');
      if (!isClosed) emit(OnboardingState.error(e));
    }
  }

  /// Asks again, keeping what is shown until the answer arrives ("Check
  /// again", pull to refresh, back to the app). Throws if it couldn't be
  /// loaded.
  Future<void> refresh() async {
    if (state is! OnboardingLoaded) return load();
    final onboarding = await _repository.onboarding();
    if (!isClosed) emit(OnboardingState.loaded(onboarding));
  }

  /// Shows [application], just sent, as the latest one.
  void applicationSent(StoreApplicationModel application) {
    if (state case OnboardingLoaded(:final onboarding)) {
      emit(OnboardingState.loaded(onboarding.withApplication(application)));
    } else {
      load();
    }
  }
}
