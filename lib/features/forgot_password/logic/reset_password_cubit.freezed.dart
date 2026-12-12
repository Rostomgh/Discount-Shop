// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reset_password_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResetPasswordState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState()';
}


}

/// @nodoc
class $ResetPasswordStateCopyWith<$Res>  {
$ResetPasswordStateCopyWith(ResetPasswordState _, $Res Function(ResetPasswordState) __);
}


/// Adds pattern-matching-related methods to [ResetPasswordState].
extension ResetPasswordStatePatterns on ResetPasswordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ResetPasswordInitial value)?  initial,TResult Function( ResetPasswordSaving value)?  saving,TResult Function( ResetPasswordDone value)?  done,TResult Function( ResetPasswordResending value)?  resending,TResult Function( ResetPasswordCodeSent value)?  codeSent,TResult Function( ResetPasswordFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ResetPasswordInitial() when initial != null:
return initial(_that);case ResetPasswordSaving() when saving != null:
return saving(_that);case ResetPasswordDone() when done != null:
return done(_that);case ResetPasswordResending() when resending != null:
return resending(_that);case ResetPasswordCodeSent() when codeSent != null:
return codeSent(_that);case ResetPasswordFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ResetPasswordInitial value)  initial,required TResult Function( ResetPasswordSaving value)  saving,required TResult Function( ResetPasswordDone value)  done,required TResult Function( ResetPasswordResending value)  resending,required TResult Function( ResetPasswordCodeSent value)  codeSent,required TResult Function( ResetPasswordFailure value)  failure,}){
final _that = this;
switch (_that) {
case ResetPasswordInitial():
return initial(_that);case ResetPasswordSaving():
return saving(_that);case ResetPasswordDone():
return done(_that);case ResetPasswordResending():
return resending(_that);case ResetPasswordCodeSent():
return codeSent(_that);case ResetPasswordFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ResetPasswordInitial value)?  initial,TResult? Function( ResetPasswordSaving value)?  saving,TResult? Function( ResetPasswordDone value)?  done,TResult? Function( ResetPasswordResending value)?  resending,TResult? Function( ResetPasswordCodeSent value)?  codeSent,TResult? Function( ResetPasswordFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ResetPasswordInitial() when initial != null:
return initial(_that);case ResetPasswordSaving() when saving != null:
return saving(_that);case ResetPasswordDone() when done != null:
return done(_that);case ResetPasswordResending() when resending != null:
return resending(_that);case ResetPasswordCodeSent() when codeSent != null:
return codeSent(_that);case ResetPasswordFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  saving,TResult Function()?  done,TResult Function()?  resending,TResult Function()?  codeSent,TResult Function( Object error)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ResetPasswordInitial() when initial != null:
return initial();case ResetPasswordSaving() when saving != null:
return saving();case ResetPasswordDone() when done != null:
return done();case ResetPasswordResending() when resending != null:
return resending();case ResetPasswordCodeSent() when codeSent != null:
return codeSent();case ResetPasswordFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  saving,required TResult Function()  done,required TResult Function()  resending,required TResult Function()  codeSent,required TResult Function( Object error)  failure,}) {final _that = this;
switch (_that) {
case ResetPasswordInitial():
return initial();case ResetPasswordSaving():
return saving();case ResetPasswordDone():
return done();case ResetPasswordResending():
return resending();case ResetPasswordCodeSent():
return codeSent();case ResetPasswordFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  saving,TResult? Function()?  done,TResult? Function()?  resending,TResult? Function()?  codeSent,TResult? Function( Object error)?  failure,}) {final _that = this;
switch (_that) {
case ResetPasswordInitial() when initial != null:
return initial();case ResetPasswordSaving() when saving != null:
return saving();case ResetPasswordDone() when done != null:
return done();case ResetPasswordResending() when resending != null:
return resending();case ResetPasswordCodeSent() when codeSent != null:
return codeSent();case ResetPasswordFailure() when failure != null:
return failure(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class ResetPasswordInitial with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.initial()';
}


}




/// @nodoc


class ResetPasswordSaving with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordSaving();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.saving'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.saving()';
}


}




/// @nodoc


class ResetPasswordDone with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordDone();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.done'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.done()';
}


}




/// @nodoc


class ResetPasswordResending with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordResending();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.resending'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordResending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.resending()';
}


}




/// @nodoc


class ResetPasswordCodeSent with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordCodeSent();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.codeSent'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordCodeSent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.codeSent()';
}


}




/// @nodoc


class ResetPasswordFailure with DiagnosticableTreeMixin implements ResetPasswordState {
  const ResetPasswordFailure(this.error);
  

 final  Object error;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetPasswordFailureCopyWith<ResetPasswordFailure> get copyWith => _$ResetPasswordFailureCopyWithImpl<ResetPasswordFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ResetPasswordState.failure'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordFailure&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ResetPasswordState.failure(error: $error)';
}


}

/// @nodoc
abstract mixin class $ResetPasswordFailureCopyWith<$Res> implements $ResetPasswordStateCopyWith<$Res> {
  factory $ResetPasswordFailureCopyWith(ResetPasswordFailure value, $Res Function(ResetPasswordFailure) _then) = _$ResetPasswordFailureCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$ResetPasswordFailureCopyWithImpl<$Res>
    implements $ResetPasswordFailureCopyWith<$Res> {
  _$ResetPasswordFailureCopyWithImpl(this._self, this._then);

  final ResetPasswordFailure _self;
  final $Res Function(ResetPasswordFailure) _then;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(ResetPasswordFailure(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
