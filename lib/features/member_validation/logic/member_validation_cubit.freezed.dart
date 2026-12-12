// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_validation_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemberValidationState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MemberValidationState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberValidationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MemberValidationState()';
}


}

/// @nodoc
class $MemberValidationStateCopyWith<$Res>  {
$MemberValidationStateCopyWith(MemberValidationState _, $Res Function(MemberValidationState) __);
}


/// Adds pattern-matching-related methods to [MemberValidationState].
extension MemberValidationStatePatterns on MemberValidationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MemberValidationLoading value)?  loading,TResult Function( MemberValidationLoaded value)?  loaded,TResult Function( MemberValidationError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MemberValidationLoading() when loading != null:
return loading(_that);case MemberValidationLoaded() when loaded != null:
return loaded(_that);case MemberValidationError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MemberValidationLoading value)  loading,required TResult Function( MemberValidationLoaded value)  loaded,required TResult Function( MemberValidationError value)  error,}){
final _that = this;
switch (_that) {
case MemberValidationLoading():
return loading(_that);case MemberValidationLoaded():
return loaded(_that);case MemberValidationError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MemberValidationLoading value)?  loading,TResult? Function( MemberValidationLoaded value)?  loaded,TResult? Function( MemberValidationError value)?  error,}){
final _that = this;
switch (_that) {
case MemberValidationLoading() when loading != null:
return loading(_that);case MemberValidationLoaded() when loaded != null:
return loaded(_that);case MemberValidationError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( MemberModel member,  List<DiscountModel> offers,  int? selectedId,  Map<int, ProductModel> products,  bool redeeming)?  loaded,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MemberValidationLoading() when loading != null:
return loading();case MemberValidationLoaded() when loaded != null:
return loaded(_that.member,_that.offers,_that.selectedId,_that.products,_that.redeeming);case MemberValidationError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( MemberModel member,  List<DiscountModel> offers,  int? selectedId,  Map<int, ProductModel> products,  bool redeeming)  loaded,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case MemberValidationLoading():
return loading();case MemberValidationLoaded():
return loaded(_that.member,_that.offers,_that.selectedId,_that.products,_that.redeeming);case MemberValidationError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( MemberModel member,  List<DiscountModel> offers,  int? selectedId,  Map<int, ProductModel> products,  bool redeeming)?  loaded,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case MemberValidationLoading() when loading != null:
return loading();case MemberValidationLoaded() when loaded != null:
return loaded(_that.member,_that.offers,_that.selectedId,_that.products,_that.redeeming);case MemberValidationError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class MemberValidationLoading with DiagnosticableTreeMixin implements MemberValidationState {
  const MemberValidationLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MemberValidationState.loading'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberValidationLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MemberValidationState.loading()';
}


}




/// @nodoc


class MemberValidationLoaded with DiagnosticableTreeMixin implements MemberValidationState {
  const MemberValidationLoaded({required this.member, required final  List<DiscountModel> offers, this.selectedId, final  Map<int, ProductModel> products = const <int, ProductModel>{}, this.redeeming = false}): _offers = offers,_products = products;
  

 final  MemberModel member;
 final  List<DiscountModel> _offers;
 List<DiscountModel> get offers {
  if (_offers is EqualUnmodifiableListView) return _offers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offers);
}

 final  int? selectedId;
 final  Map<int, ProductModel> _products;
@JsonKey() Map<int, ProductModel> get products {
  if (_products is EqualUnmodifiableMapView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_products);
}

/// The discount is being applied.
@JsonKey() final  bool redeeming;

/// Create a copy of MemberValidationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberValidationLoadedCopyWith<MemberValidationLoaded> get copyWith => _$MemberValidationLoadedCopyWithImpl<MemberValidationLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MemberValidationState.loaded'))
    ..add(DiagnosticsProperty('member', member))..add(DiagnosticsProperty('offers', offers))..add(DiagnosticsProperty('selectedId', selectedId))..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('redeeming', redeeming));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberValidationLoaded&&(identical(other.member, member) || other.member == member)&&const DeepCollectionEquality().equals(other._offers, _offers)&&(identical(other.selectedId, selectedId) || other.selectedId == selectedId)&&const DeepCollectionEquality().equals(other._products, _products)&&(identical(other.redeeming, redeeming) || other.redeeming == redeeming));
}


@override
int get hashCode => Object.hash(runtimeType,member,const DeepCollectionEquality().hash(_offers),selectedId,const DeepCollectionEquality().hash(_products),redeeming);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MemberValidationState.loaded(member: $member, offers: $offers, selectedId: $selectedId, products: $products, redeeming: $redeeming)';
}


}

/// @nodoc
abstract mixin class $MemberValidationLoadedCopyWith<$Res> implements $MemberValidationStateCopyWith<$Res> {
  factory $MemberValidationLoadedCopyWith(MemberValidationLoaded value, $Res Function(MemberValidationLoaded) _then) = _$MemberValidationLoadedCopyWithImpl;
@useResult
$Res call({
 MemberModel member, List<DiscountModel> offers, int? selectedId, Map<int, ProductModel> products, bool redeeming
});




}
/// @nodoc
class _$MemberValidationLoadedCopyWithImpl<$Res>
    implements $MemberValidationLoadedCopyWith<$Res> {
  _$MemberValidationLoadedCopyWithImpl(this._self, this._then);

  final MemberValidationLoaded _self;
  final $Res Function(MemberValidationLoaded) _then;

/// Create a copy of MemberValidationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? member = null,Object? offers = null,Object? selectedId = freezed,Object? products = null,Object? redeeming = null,}) {
  return _then(MemberValidationLoaded(
member: null == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as MemberModel,offers: null == offers ? _self._offers : offers // ignore: cast_nullable_to_non_nullable
as List<DiscountModel>,selectedId: freezed == selectedId ? _self.selectedId : selectedId // ignore: cast_nullable_to_non_nullable
as int?,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as Map<int, ProductModel>,redeeming: null == redeeming ? _self.redeeming : redeeming // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class MemberValidationError with DiagnosticableTreeMixin implements MemberValidationState {
  const MemberValidationError(this.error);
  

 final  Object error;

/// Create a copy of MemberValidationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberValidationErrorCopyWith<MemberValidationError> get copyWith => _$MemberValidationErrorCopyWithImpl<MemberValidationError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'MemberValidationState.error'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberValidationError&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'MemberValidationState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $MemberValidationErrorCopyWith<$Res> implements $MemberValidationStateCopyWith<$Res> {
  factory $MemberValidationErrorCopyWith(MemberValidationError value, $Res Function(MemberValidationError) _then) = _$MemberValidationErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$MemberValidationErrorCopyWithImpl<$Res>
    implements $MemberValidationErrorCopyWith<$Res> {
  _$MemberValidationErrorCopyWithImpl(this._self, this._then);

  final MemberValidationError _self;
  final $Res Function(MemberValidationError) _then;

/// Create a copy of MemberValidationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(MemberValidationError(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
