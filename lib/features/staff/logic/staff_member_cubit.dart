import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/constant/enums.dart';
import '../model/staff_model.dart';
import '../model/staff_repository.dart';

part 'staff_member_state.dart';
part 'staff_member_cubit.freezed.dart';

/// Adds a person to the staff, or changes what [member] may do and where
/// (or takes their access away). Created for each visit of the form.
class StaffMemberCubit extends Cubit<StaffMemberState> {
  StaffMemberCubit(this._repository, {this.member})
    : super(const StaffMemberState.initial());

  final StaffRepository _repository;

  /// The member being changed; null when adding one.
  final StaffModel? member;

  Future<void> save(StaffInputModel data) async {
    if (state is StaffMemberSaving) return;
    emit(const StaffMemberState.saving());
    try {
      final member = this.member;
      final saved = member == null
          ? await _repository.add(data)
          : await _repository.update(member, data);
      if (!isClosed) emit(StaffMemberState.saved(saved));
    } catch (e) {
      debugPrint('Saving the staff member failed: $e');
      if (!isClosed) emit(StaffMemberState.failure(e));
    }
  }

  /// Takes [member]'s store access away.
  Future<void> revoke() async {
    final member = this.member;
    if (member == null || state is StaffMemberSaving) return;
    emit(const StaffMemberState.saving());
    try {
      await _repository.revoke(member);
      if (!isClosed) {
        emit(StaffMemberState.saved(member.withStatus(StaffStatus.revoked)));
      }
    } catch (e) {
      debugPrint('Revoking the staff member failed: $e');
      if (!isClosed) emit(StaffMemberState.failure(e));
    }
  }
}
