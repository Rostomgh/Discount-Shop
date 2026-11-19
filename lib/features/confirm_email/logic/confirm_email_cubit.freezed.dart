// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'confirm_email_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConfirmEmailState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState()';
}


}

/// @nodoc
class $ConfirmEmailStateCopyWith<$Res>  {
$ConfirmEmailStateCopyWith(ConfirmEmailState _, $Res Function(ConfirmEmailState) __);
}


/// Adds pattern-matching-related methods to [ConfirmEmailState].
extension ConfirmEmailStatePatterns on ConfirmEmailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConfirmEmailInitial value)?  initial,TResult Function( ConfirmEmailVerifying value)?  verifying,TResult Function( ConfirmEmailVerified value)?  verified,TResult Function( ConfirmEmailResending value)?  resending,TResult Function( ConfirmEmailCodeSent value)?  codeSent,TResult Function( ConfirmEmailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConfirmEmailInitial() when initial != null:
return initial(_that);case ConfirmEmailVerifying() when verifying != null:
return verifying(_that);case ConfirmEmailVerified() when verified != null:
return verified(_that);case ConfirmEmailResending() when resending != null:
return resending(_that);case ConfirmEmailCodeSent() when codeSent != null:
return codeSent(_that);case ConfirmEmailFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConfirmEmailInitial value)  initial,required TResult Function( ConfirmEmailVerifying value)  verifying,required TResult Function( ConfirmEmailVerified value)  verified,required TResult Function( ConfirmEmailResending value)  resending,required TResult Function( ConfirmEmailCodeSent value)  codeSent,required TResult Function( ConfirmEmailFailure value)  failure,}){
final _that = this;
switch (_that) {
case ConfirmEmailInitial():
return initial(_that);case ConfirmEmailVerifying():
return verifying(_that);case ConfirmEmailVerified():
return verified(_that);case ConfirmEmailResending():
return resending(_that);case ConfirmEmailCodeSent():
return codeSent(_that);case ConfirmEmailFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConfirmEmailInitial value)?  initial,TResult? Function( ConfirmEmailVerifying value)?  verifying,TResult? Function( ConfirmEmailVerified value)?  verified,TResult? Function( ConfirmEmailResending value)?  resending,TResult? Function( ConfirmEmailCodeSent value)?  codeSent,TResult? Function( ConfirmEmailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ConfirmEmailInitial() when initial != null:
return initial(_that);case ConfirmEmailVerifying() when verifying != null:
return verifying(_that);case ConfirmEmailVerified() when verified != null:
return verified(_that);case ConfirmEmailResending() when resending != null:
return resending(_that);case ConfirmEmailCodeSent() when codeSent != null:
return codeSent(_that);case ConfirmEmailFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  verifying,TResult Function()?  verified,TResult Function()?  resending,TResult Function()?  codeSent,TResult Function( Object error)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConfirmEmailInitial() when initial != null:
return initial();case ConfirmEmailVerifying() when verifying != null:
return verifying();case ConfirmEmailVerified() when verified != null:
return verified();case ConfirmEmailResending() when resending != null:
return resending();case ConfirmEmailCodeSent() when codeSent != null:
return codeSent();case ConfirmEmailFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  verifying,required TResult Function()  verified,required TResult Function()  resending,required TResult Function()  codeSent,required TResult Function( Object error)  failure,}) {final _that = this;
switch (_that) {
case ConfirmEmailInitial():
return initial();case ConfirmEmailVerifying():
return verifying();case ConfirmEmailVerified():
return verified();case ConfirmEmailResending():
return resending();case ConfirmEmailCodeSent():
return codeSent();case ConfirmEmailFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  verifying,TResult? Function()?  verified,TResult? Function()?  resending,TResult? Function()?  codeSent,TResult? Function( Object error)?  failure,}) {final _that = this;
switch (_that) {
case ConfirmEmailInitial() when initial != null:
return initial();case ConfirmEmailVerifying() when verifying != null:
return verifying();case ConfirmEmailVerified() when verified != null:
return verified();case ConfirmEmailResending() when resending != null:
return resending();case ConfirmEmailCodeSent() when codeSent != null:
return codeSent();case ConfirmEmailFailure() when failure != null:
return failure(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class ConfirmEmailInitial with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.initial()';
}


}




/// @nodoc


class ConfirmEmailVerifying with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailVerifying();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.verifying'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailVerifying);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.verifying()';
}


}




/// @nodoc


class ConfirmEmailVerified with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailVerified();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.verified'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailVerified);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.verified()';
}


}




/// @nodoc


class ConfirmEmailResending with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailResending();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.resending'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailResending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.resending()';
}


}




/// @nodoc


class ConfirmEmailCodeSent with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailCodeSent();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.codeSent'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailCodeSent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.codeSent()';
}


}




/// @nodoc


class ConfirmEmailFailure with DiagnosticableTreeMixin implements ConfirmEmailState {
  const ConfirmEmailFailure(this.error);
  

 final  Object error;

/// Create a copy of ConfirmEmailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfirmEmailFailureCopyWith<ConfirmEmailFailure> get copyWith => _$ConfirmEmailFailureCopyWithImpl<ConfirmEmailFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ConfirmEmailState.failure'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmEmailFailure&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ConfirmEmailState.failure(error: $error)';
}


}

/// @nodoc
abstract mixin class $ConfirmEmailFailureCopyWith<$Res> implements $ConfirmEmailStateCopyWith<$Res> {
  factory $ConfirmEmailFailureCopyWith(ConfirmEmailFailure value, $Res Function(ConfirmEmailFailure) _then) = _$ConfirmEmailFailureCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$ConfirmEmailFailureCopyWithImpl<$Res>
    implements $ConfirmEmailFailureCopyWith<$Res> {
  _$ConfirmEmailFailureCopyWithImpl(this._self, this._then);

  final ConfirmEmailFailure _self;
  final $Res Function(ConfirmEmailFailure) _then;

/// Create a copy of ConfirmEmailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(ConfirmEmailFailure(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
