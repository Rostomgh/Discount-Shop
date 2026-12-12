// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discounts_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscountsState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DiscountsState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DiscountsState()';
}


}

/// @nodoc
class $DiscountsStateCopyWith<$Res>  {
$DiscountsStateCopyWith(DiscountsState _, $Res Function(DiscountsState) __);
}


/// Adds pattern-matching-related methods to [DiscountsState].
extension DiscountsStatePatterns on DiscountsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DiscountsInitial value)?  initial,TResult Function( DiscountsLoading value)?  loading,TResult Function( DiscountsLoaded value)?  loaded,TResult Function( DiscountsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DiscountsInitial() when initial != null:
return initial(_that);case DiscountsLoading() when loading != null:
return loading(_that);case DiscountsLoaded() when loaded != null:
return loaded(_that);case DiscountsError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DiscountsInitial value)  initial,required TResult Function( DiscountsLoading value)  loading,required TResult Function( DiscountsLoaded value)  loaded,required TResult Function( DiscountsError value)  error,}){
final _that = this;
switch (_that) {
case DiscountsInitial():
return initial(_that);case DiscountsLoading():
return loading(_that);case DiscountsLoaded():
return loaded(_that);case DiscountsError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DiscountsInitial value)?  initial,TResult? Function( DiscountsLoading value)?  loading,TResult? Function( DiscountsLoaded value)?  loaded,TResult? Function( DiscountsError value)?  error,}){
final _that = this;
switch (_that) {
case DiscountsInitial() when initial != null:
return initial(_that);case DiscountsLoading() when loading != null:
return loading(_that);case DiscountsLoaded() when loaded != null:
return loaded(_that);case DiscountsError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<DiscountModel> discounts,  Set<int> busy)?  loaded,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DiscountsInitial() when initial != null:
return initial();case DiscountsLoading() when loading != null:
return loading();case DiscountsLoaded() when loaded != null:
return loaded(_that.discounts,_that.busy);case DiscountsError() when error != null:
return error(_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<DiscountModel> discounts,  Set<int> busy)  loaded,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case DiscountsInitial():
return initial();case DiscountsLoading():
return loading();case DiscountsLoaded():
return loaded(_that.discounts,_that.busy);case DiscountsError():
return error(_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<DiscountModel> discounts,  Set<int> busy)?  loaded,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case DiscountsInitial() when initial != null:
return initial();case DiscountsLoading() when loading != null:
return loading();case DiscountsLoaded() when loaded != null:
return loaded(_that.discounts,_that.busy);case DiscountsError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class DiscountsInitial with DiagnosticableTreeMixin implements DiscountsState {
  const DiscountsInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DiscountsState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DiscountsState.initial()';
}


}




/// @nodoc


class DiscountsLoading with DiagnosticableTreeMixin implements DiscountsState {
  const DiscountsLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DiscountsState.loading'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DiscountsState.loading()';
}


}




/// @nodoc


class DiscountsLoaded with DiagnosticableTreeMixin implements DiscountsState {
  const DiscountsLoaded({required final  List<DiscountModel> discounts, final  Set<int> busy = const <int>{}}): _discounts = discounts,_busy = busy;
  

 final  List<DiscountModel> _discounts;
 List<DiscountModel> get discounts {
  if (_discounts is EqualUnmodifiableListView) return _discounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_discounts);
}

 final  Set<int> _busy;
@JsonKey() Set<int> get busy {
  if (_busy is EqualUnmodifiableSetView) return _busy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_busy);
}


/// Create a copy of DiscountsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscountsLoadedCopyWith<DiscountsLoaded> get copyWith => _$DiscountsLoadedCopyWithImpl<DiscountsLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DiscountsState.loaded'))
    ..add(DiagnosticsProperty('discounts', discounts))..add(DiagnosticsProperty('busy', busy));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountsLoaded&&const DeepCollectionEquality().equals(other._discounts, _discounts)&&const DeepCollectionEquality().equals(other._busy, _busy));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_discounts),const DeepCollectionEquality().hash(_busy));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DiscountsState.loaded(discounts: $discounts, busy: $busy)';
}


}

/// @nodoc
abstract mixin class $DiscountsLoadedCopyWith<$Res> implements $DiscountsStateCopyWith<$Res> {
  factory $DiscountsLoadedCopyWith(DiscountsLoaded value, $Res Function(DiscountsLoaded) _then) = _$DiscountsLoadedCopyWithImpl;
@useResult
$Res call({
 List<DiscountModel> discounts, Set<int> busy
});




}
/// @nodoc
class _$DiscountsLoadedCopyWithImpl<$Res>
    implements $DiscountsLoadedCopyWith<$Res> {
  _$DiscountsLoadedCopyWithImpl(this._self, this._then);

  final DiscountsLoaded _self;
  final $Res Function(DiscountsLoaded) _then;

/// Create a copy of DiscountsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? discounts = null,Object? busy = null,}) {
  return _then(DiscountsLoaded(
discounts: null == discounts ? _self._discounts : discounts // ignore: cast_nullable_to_non_nullable
as List<DiscountModel>,busy: null == busy ? _self._busy : busy // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}


}

/// @nodoc


class DiscountsError with DiagnosticableTreeMixin implements DiscountsState {
  const DiscountsError(this.error);
  

 final  Object error;

/// Create a copy of DiscountsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscountsErrorCopyWith<DiscountsError> get copyWith => _$DiscountsErrorCopyWithImpl<DiscountsError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DiscountsState.error'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountsError&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DiscountsState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $DiscountsErrorCopyWith<$Res> implements $DiscountsStateCopyWith<$Res> {
  factory $DiscountsErrorCopyWith(DiscountsError value, $Res Function(DiscountsError) _then) = _$DiscountsErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$DiscountsErrorCopyWithImpl<$Res>
    implements $DiscountsErrorCopyWith<$Res> {
  _$DiscountsErrorCopyWithImpl(this._self, this._then);

  final DiscountsError _self;
  final $Res Function(DiscountsError) _then;

/// Create a copy of DiscountsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(DiscountsError(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
