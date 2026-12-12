// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'new_support_request_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NewSupportRequestState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NewSupportRequestState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSupportRequestState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NewSupportRequestState()';
}


}

/// @nodoc
class $NewSupportRequestStateCopyWith<$Res>  {
$NewSupportRequestStateCopyWith(NewSupportRequestState _, $Res Function(NewSupportRequestState) __);
}


/// Adds pattern-matching-related methods to [NewSupportRequestState].
extension NewSupportRequestStatePatterns on NewSupportRequestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NewSupportRequestInitial value)?  initial,TResult Function( NewSupportRequestSending value)?  sending,TResult Function( NewSupportRequestSent value)?  sent,TResult Function( NewSupportRequestFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NewSupportRequestInitial() when initial != null:
return initial(_that);case NewSupportRequestSending() when sending != null:
return sending(_that);case NewSupportRequestSent() when sent != null:
return sent(_that);case NewSupportRequestFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NewSupportRequestInitial value)  initial,required TResult Function( NewSupportRequestSending value)  sending,required TResult Function( NewSupportRequestSent value)  sent,required TResult Function( NewSupportRequestFailure value)  failure,}){
final _that = this;
switch (_that) {
case NewSupportRequestInitial():
return initial(_that);case NewSupportRequestSending():
return sending(_that);case NewSupportRequestSent():
return sent(_that);case NewSupportRequestFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NewSupportRequestInitial value)?  initial,TResult? Function( NewSupportRequestSending value)?  sending,TResult? Function( NewSupportRequestSent value)?  sent,TResult? Function( NewSupportRequestFailure value)?  failure,}){
final _that = this;
switch (_that) {
case NewSupportRequestInitial() when initial != null:
return initial(_that);case NewSupportRequestSending() when sending != null:
return sending(_that);case NewSupportRequestSent() when sent != null:
return sent(_that);case NewSupportRequestFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  sending,TResult Function( SupportRequestModel request)?  sent,TResult Function( Object error)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NewSupportRequestInitial() when initial != null:
return initial();case NewSupportRequestSending() when sending != null:
return sending();case NewSupportRequestSent() when sent != null:
return sent(_that.request);case NewSupportRequestFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  sending,required TResult Function( SupportRequestModel request)  sent,required TResult Function( Object error)  failure,}) {final _that = this;
switch (_that) {
case NewSupportRequestInitial():
return initial();case NewSupportRequestSending():
return sending();case NewSupportRequestSent():
return sent(_that.request);case NewSupportRequestFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  sending,TResult? Function( SupportRequestModel request)?  sent,TResult? Function( Object error)?  failure,}) {final _that = this;
switch (_that) {
case NewSupportRequestInitial() when initial != null:
return initial();case NewSupportRequestSending() when sending != null:
return sending();case NewSupportRequestSent() when sent != null:
return sent(_that.request);case NewSupportRequestFailure() when failure != null:
return failure(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class NewSupportRequestInitial with DiagnosticableTreeMixin implements NewSupportRequestState {
  const NewSupportRequestInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NewSupportRequestState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSupportRequestInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NewSupportRequestState.initial()';
}


}




/// @nodoc


class NewSupportRequestSending with DiagnosticableTreeMixin implements NewSupportRequestState {
  const NewSupportRequestSending();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NewSupportRequestState.sending'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSupportRequestSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NewSupportRequestState.sending()';
}


}




/// @nodoc


class NewSupportRequestSent with DiagnosticableTreeMixin implements NewSupportRequestState {
  const NewSupportRequestSent(this.request);
  

 final  SupportRequestModel request;

/// Create a copy of NewSupportRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewSupportRequestSentCopyWith<NewSupportRequestSent> get copyWith => _$NewSupportRequestSentCopyWithImpl<NewSupportRequestSent>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NewSupportRequestState.sent'))
    ..add(DiagnosticsProperty('request', request));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSupportRequestSent&&(identical(other.request, request) || other.request == request));
}


@override
int get hashCode => Object.hash(runtimeType,request);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NewSupportRequestState.sent(request: $request)';
}


}

/// @nodoc
abstract mixin class $NewSupportRequestSentCopyWith<$Res> implements $NewSupportRequestStateCopyWith<$Res> {
  factory $NewSupportRequestSentCopyWith(NewSupportRequestSent value, $Res Function(NewSupportRequestSent) _then) = _$NewSupportRequestSentCopyWithImpl;
@useResult
$Res call({
 SupportRequestModel request
});




}
/// @nodoc
class _$NewSupportRequestSentCopyWithImpl<$Res>
    implements $NewSupportRequestSentCopyWith<$Res> {
  _$NewSupportRequestSentCopyWithImpl(this._self, this._then);

  final NewSupportRequestSent _self;
  final $Res Function(NewSupportRequestSent) _then;

/// Create a copy of NewSupportRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,}) {
  return _then(NewSupportRequestSent(
null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as SupportRequestModel,
  ));
}


}

/// @nodoc


class NewSupportRequestFailure with DiagnosticableTreeMixin implements NewSupportRequestState {
  const NewSupportRequestFailure(this.error);
  

 final  Object error;

/// Create a copy of NewSupportRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewSupportRequestFailureCopyWith<NewSupportRequestFailure> get copyWith => _$NewSupportRequestFailureCopyWithImpl<NewSupportRequestFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NewSupportRequestState.failure'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSupportRequestFailure&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NewSupportRequestState.failure(error: $error)';
}


}

/// @nodoc
abstract mixin class $NewSupportRequestFailureCopyWith<$Res> implements $NewSupportRequestStateCopyWith<$Res> {
  factory $NewSupportRequestFailureCopyWith(NewSupportRequestFailure value, $Res Function(NewSupportRequestFailure) _then) = _$NewSupportRequestFailureCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$NewSupportRequestFailureCopyWithImpl<$Res>
    implements $NewSupportRequestFailureCopyWith<$Res> {
  _$NewSupportRequestFailureCopyWithImpl(this._self, this._then);

  final NewSupportRequestFailure _self;
  final $Res Function(NewSupportRequestFailure) _then;

/// Create a copy of NewSupportRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(NewSupportRequestFailure(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
