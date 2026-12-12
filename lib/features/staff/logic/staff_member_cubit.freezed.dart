// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_member_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StaffMemberState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffMemberState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffMemberState()';
}


}

/// @nodoc
class $StaffMemberStateCopyWith<$Res>  {
$StaffMemberStateCopyWith(StaffMemberState _, $Res Function(StaffMemberState) __);
}


/// Adds pattern-matching-related methods to [StaffMemberState].
extension StaffMemberStatePatterns on StaffMemberState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StaffMemberInitial value)?  initial,TResult Function( StaffMemberSaving value)?  saving,TResult Function( StaffMemberSaved value)?  saved,TResult Function( StaffMemberFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StaffMemberInitial() when initial != null:
return initial(_that);case StaffMemberSaving() when saving != null:
return saving(_that);case StaffMemberSaved() when saved != null:
return saved(_that);case StaffMemberFailure() when failure != null:
return failure(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StaffMemberInitial value)  initial,required TResult Function( StaffMemberSaving value)  saving,required TResult Function( StaffMemberSaved value)  saved,required TResult Function( StaffMemberFailure value)  failure,}){
final _that = this;
switch (_that) {
case StaffMemberInitial():
return initial(_that);case StaffMemberSaving():
return saving(_that);case StaffMemberSaved():
return saved(_that);case StaffMemberFailure():
return failure(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StaffMemberInitial value)?  initial,TResult? Function( StaffMemberSaving value)?  saving,TResult? Function( StaffMemberSaved value)?  saved,TResult? Function( StaffMemberFailure value)?  failure,}){
final _that = this;
switch (_that) {
case StaffMemberInitial() when initial != null:
return initial(_that);case StaffMemberSaving() when saving != null:
return saving(_that);case StaffMemberSaved() when saved != null:
return saved(_that);case StaffMemberFailure() when failure != null:
return failure(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  saving,TResult Function( StaffModel member)?  saved,TResult Function( Object error)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StaffMemberInitial() when initial != null:
return initial();case StaffMemberSaving() when saving != null:
return saving();case StaffMemberSaved() when saved != null:
return saved(_that.member);case StaffMemberFailure() when failure != null:
return failure(_that.error);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  saving,required TResult Function( StaffModel member)  saved,required TResult Function( Object error)  failure,}) {final _that = this;
switch (_that) {
case StaffMemberInitial():
return initial();case StaffMemberSaving():
return saving();case StaffMemberSaved():
return saved(_that.member);case StaffMemberFailure():
return failure(_that.error);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  saving,TResult? Function( StaffModel member)?  saved,TResult? Function( Object error)?  failure,}) {final _that = this;
switch (_that) {
case StaffMemberInitial() when initial != null:
return initial();case StaffMemberSaving() when saving != null:
return saving();case StaffMemberSaved() when saved != null:
return saved(_that.member);case StaffMemberFailure() when failure != null:
return failure(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class StaffMemberInitial with DiagnosticableTreeMixin implements StaffMemberState {
  const StaffMemberInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffMemberState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffMemberState.initial()';
}


}




/// @nodoc


class StaffMemberSaving with DiagnosticableTreeMixin implements StaffMemberState {
  const StaffMemberSaving();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffMemberState.saving'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffMemberState.saving()';
}


}




/// @nodoc


class StaffMemberSaved with DiagnosticableTreeMixin implements StaffMemberState {
  const StaffMemberSaved(this.member);
  

 final  StaffModel member;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberSavedCopyWith<StaffMemberSaved> get copyWith => _$StaffMemberSavedCopyWithImpl<StaffMemberSaved>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffMemberState.saved'))
    ..add(DiagnosticsProperty('member', member));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberSaved&&(identical(other.member, member) || other.member == member));
}


@override
int get hashCode => Object.hash(runtimeType,member);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffMemberState.saved(member: $member)';
}


}

/// @nodoc
abstract mixin class $StaffMemberSavedCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberSavedCopyWith(StaffMemberSaved value, $Res Function(StaffMemberSaved) _then) = _$StaffMemberSavedCopyWithImpl;
@useResult
$Res call({
 StaffModel member
});




}
/// @nodoc
class _$StaffMemberSavedCopyWithImpl<$Res>
    implements $StaffMemberSavedCopyWith<$Res> {
  _$StaffMemberSavedCopyWithImpl(this._self, this._then);

  final StaffMemberSaved _self;
  final $Res Function(StaffMemberSaved) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? member = null,}) {
  return _then(StaffMemberSaved(
null == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as StaffModel,
  ));
}


}

/// @nodoc


class StaffMemberFailure with DiagnosticableTreeMixin implements StaffMemberState {
  const StaffMemberFailure(this.error);
  

 final  Object error;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberFailureCopyWith<StaffMemberFailure> get copyWith => _$StaffMemberFailureCopyWithImpl<StaffMemberFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffMemberState.failure'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberFailure&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffMemberState.failure(error: $error)';
}


}

/// @nodoc
abstract mixin class $StaffMemberFailureCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberFailureCopyWith(StaffMemberFailure value, $Res Function(StaffMemberFailure) _then) = _$StaffMemberFailureCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$StaffMemberFailureCopyWithImpl<$Res>
    implements $StaffMemberFailureCopyWith<$Res> {
  _$StaffMemberFailureCopyWithImpl(this._self, this._then);

  final StaffMemberFailure _self;
  final $Res Function(StaffMemberFailure) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(StaffMemberFailure(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
