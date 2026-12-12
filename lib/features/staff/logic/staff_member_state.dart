part of 'staff_member_cubit.dart';

@freezed
sealed class StaffMemberState with _$StaffMemberState {
  const factory StaffMemberState.initial() = StaffMemberInitial;
  const factory StaffMemberState.saving() = StaffMemberSaving;

  /// [member] as the API saved it (revoked after [StaffMemberCubit.revoke]).
  const factory StaffMemberState.saved(StaffModel member) = StaffMemberSaved;

  /// Usually an ApiException.
  const factory StaffMemberState.failure(Object error) = StaffMemberFailure;
}
