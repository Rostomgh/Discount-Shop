// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'become_partner_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BecomePartnerState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'BecomePartnerState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BecomePartnerState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'BecomePartnerState()';
}


}

/// @nodoc
class $BecomePartnerStateCopyWith<$Res>  {
$BecomePartnerStateCopyWith(BecomePartnerState _, $Res Function(BecomePartnerState) __);
}


/// Adds pattern-matching-related methods to [BecomePartnerState].
extension BecomePartnerStatePatterns on BecomePartnerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BecomePartnerInitial value)?  initial,TResult Function( BecomePartnerSending value)?  sending,TResult Function( BecomePartnerSent value)?  sent,TResult Function( BecomePartnerFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BecomePartnerInitial() when initial != null:
return initial(_that);case BecomePartnerSending() when sending != null:
return sending(_that);case BecomePartnerSent() when sent != null:
return sent(_that);case BecomePartnerFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BecomePartnerInitial value)  initial,required TResult Function( BecomePartnerSending value)  sending,required TResult Function( BecomePartnerSent value)  sent,required TResult Function( BecomePartnerFailure value)  failure,}){
final _that = this;
switch (_that) {
case BecomePartnerInitial():
return initial(_that);case BecomePartnerSending():
return sending(_that);case BecomePartnerSent():
return sent(_that);case BecomePartnerFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BecomePartnerInitial value)?  initial,TResult? Function( BecomePartnerSending value)?  sending,TResult? Function( BecomePartnerSent value)?  sent,TResult? Function( BecomePartnerFailure value)?  failure,}){
final _that = this;
switch (_that) {
case BecomePartnerInitial() when initial != null:
return initial(_that);case BecomePartnerSending() when sending != null:
return sending(_that);case BecomePartnerSent() when sent != null:
return sent(_that);case BecomePartnerFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  sending,TResult Function( StoreApplicationModel application)?  sent,TResult Function( Object error)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BecomePartnerInitial() when initial != null:
return initial();case BecomePartnerSending() when sending != null:
return sending();case BecomePartnerSent() when sent != null:
return sent(_that.application);case BecomePartnerFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  sending,required TResult Function( StoreApplicationModel application)  sent,required TResult Function( Object error)  failure,}) {final _that = this;
switch (_that) {
case BecomePartnerInitial():
return initial();case BecomePartnerSending():
return sending();case BecomePartnerSent():
return sent(_that.application);case BecomePartnerFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  sending,TResult? Function( StoreApplicationModel application)?  sent,TResult? Function( Object error)?  failure,}) {final _that = this;
switch (_that) {
case BecomePartnerInitial() when initial != null:
return initial();case BecomePartnerSending() when sending != null:
return sending();case BecomePartnerSent() when sent != null:
return sent(_that.application);case BecomePartnerFailure() when failure != null:
return failure(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class BecomePartnerInitial with DiagnosticableTreeMixin implements BecomePartnerState {
  const BecomePartnerInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'BecomePartnerState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BecomePartnerInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'BecomePartnerState.initial()';
}


}




/// @nodoc


class BecomePartnerSending with DiagnosticableTreeMixin implements BecomePartnerState {
  const BecomePartnerSending();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'BecomePartnerState.sending'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BecomePartnerSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'BecomePartnerState.sending()';
}


}




/// @nodoc


class BecomePartnerSent with DiagnosticableTreeMixin implements BecomePartnerState {
  const BecomePartnerSent(this.application);
  

 final  StoreApplicationModel application;

/// Create a copy of BecomePartnerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BecomePartnerSentCopyWith<BecomePartnerSent> get copyWith => _$BecomePartnerSentCopyWithImpl<BecomePartnerSent>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'BecomePartnerState.sent'))
    ..add(DiagnosticsProperty('application', application));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BecomePartnerSent&&(identical(other.application, application) || other.application == application));
}


@override
int get hashCode => Object.hash(runtimeType,application);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'BecomePartnerState.sent(application: $application)';
}


}

/// @nodoc
abstract mixin class $BecomePartnerSentCopyWith<$Res> implements $BecomePartnerStateCopyWith<$Res> {
  factory $BecomePartnerSentCopyWith(BecomePartnerSent value, $Res Function(BecomePartnerSent) _then) = _$BecomePartnerSentCopyWithImpl;
@useResult
$Res call({
 StoreApplicationModel application
});




}
/// @nodoc
class _$BecomePartnerSentCopyWithImpl<$Res>
    implements $BecomePartnerSentCopyWith<$Res> {
  _$BecomePartnerSentCopyWithImpl(this._self, this._then);

  final BecomePartnerSent _self;
  final $Res Function(BecomePartnerSent) _then;

/// Create a copy of BecomePartnerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? application = null,}) {
  return _then(BecomePartnerSent(
null == application ? _self.application : application // ignore: cast_nullable_to_non_nullable
as StoreApplicationModel,
  ));
}


}

/// @nodoc


class BecomePartnerFailure with DiagnosticableTreeMixin implements BecomePartnerState {
  const BecomePartnerFailure(this.error);
  

 final  Object error;

/// Create a copy of BecomePartnerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BecomePartnerFailureCopyWith<BecomePartnerFailure> get copyWith => _$BecomePartnerFailureCopyWithImpl<BecomePartnerFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'BecomePartnerState.failure'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BecomePartnerFailure&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'BecomePartnerState.failure(error: $error)';
}


}

/// @nodoc
abstract mixin class $BecomePartnerFailureCopyWith<$Res> implements $BecomePartnerStateCopyWith<$Res> {
  factory $BecomePartnerFailureCopyWith(BecomePartnerFailure value, $Res Function(BecomePartnerFailure) _then) = _$BecomePartnerFailureCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$BecomePartnerFailureCopyWithImpl<$Res>
    implements $BecomePartnerFailureCopyWith<$Res> {
  _$BecomePartnerFailureCopyWithImpl(this._self, this._then);

  final BecomePartnerFailure _self;
  final $Res Function(BecomePartnerFailure) _then;

/// Create a copy of BecomePartnerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(BecomePartnerFailure(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
