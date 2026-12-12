part of 'become_partner_cubit.dart';

@freezed
sealed class BecomePartnerState with _$BecomePartnerState {
  const factory BecomePartnerState.initial() = BecomePartnerInitial;
  const factory BecomePartnerState.sending() = BecomePartnerSending;

  /// The API received the application; it waits for a review.
  const factory BecomePartnerState.sent(StoreApplicationModel application) =
      BecomePartnerSent;

  /// Usually an ApiException.
  const factory BecomePartnerState.failure(Object error) = BecomePartnerFailure;
}
