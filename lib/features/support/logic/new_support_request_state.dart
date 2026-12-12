part of 'new_support_request_cubit.dart';

@freezed
sealed class NewSupportRequestState with _$NewSupportRequestState {
  const factory NewSupportRequestState.initial() = NewSupportRequestInitial;
  const factory NewSupportRequestState.sending() = NewSupportRequestSending;

  /// [request] as the API saved it.
  const factory NewSupportRequestState.sent(SupportRequestModel request) =
      NewSupportRequestSent;

  /// Usually an ApiException.
  const factory NewSupportRequestState.failure(Object error) =
      NewSupportRequestFailure;
}
