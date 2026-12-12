// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coupons_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CouponsState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'CouponsState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'CouponsState()';
}


}

/// @nodoc
class $CouponsStateCopyWith<$Res>  {
$CouponsStateCopyWith(CouponsState _, $Res Function(CouponsState) __);
}


/// Adds pattern-matching-related methods to [CouponsState].
extension CouponsStatePatterns on CouponsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CouponsInitial value)?  initial,TResult Function( CouponsLoading value)?  loading,TResult Function( CouponsLoaded value)?  loaded,TResult Function( CouponsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CouponsInitial() when initial != null:
return initial(_that);case CouponsLoading() when loading != null:
return loading(_that);case CouponsLoaded() when loaded != null:
return loaded(_that);case CouponsError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CouponsInitial value)  initial,required TResult Function( CouponsLoading value)  loading,required TResult Function( CouponsLoaded value)  loaded,required TResult Function( CouponsError value)  error,}){
final _that = this;
switch (_that) {
case CouponsInitial():
return initial(_that);case CouponsLoading():
return loading(_that);case CouponsLoaded():
return loaded(_that);case CouponsError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CouponsInitial value)?  initial,TResult? Function( CouponsLoading value)?  loading,TResult? Function( CouponsLoaded value)?  loaded,TResult? Function( CouponsError value)?  error,}){
final _that = this;
switch (_that) {
case CouponsInitial() when initial != null:
return initial(_that);case CouponsLoading() when loading != null:
return loading(_that);case CouponsLoaded() when loaded != null:
return loaded(_that);case CouponsError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<CouponModel> coupons,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed,  Set<int> busy)?  loaded,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CouponsInitial() when initial != null:
return initial();case CouponsLoading() when loading != null:
return loading();case CouponsLoaded() when loaded != null:
return loaded(_that.coupons,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed,_that.busy);case CouponsError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<CouponModel> coupons,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed,  Set<int> busy)  loaded,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case CouponsInitial():
return initial();case CouponsLoading():
return loading();case CouponsLoaded():
return loaded(_that.coupons,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed,_that.busy);case CouponsError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<CouponModel> coupons,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed,  Set<int> busy)?  loaded,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case CouponsInitial() when initial != null:
return initial();case CouponsLoading() when loading != null:
return loading();case CouponsLoaded() when loaded != null:
return loaded(_that.coupons,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed,_that.busy);case CouponsError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class CouponsInitial with DiagnosticableTreeMixin implements CouponsState {
  const CouponsInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'CouponsState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'CouponsState.initial()';
}


}




/// @nodoc


class CouponsLoading with DiagnosticableTreeMixin implements CouponsState {
  const CouponsLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'CouponsState.loading'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'CouponsState.loading()';
}


}




/// @nodoc


class CouponsLoaded with DiagnosticableTreeMixin implements CouponsState {
  const CouponsLoaded({required final  List<CouponModel> coupons, this.page = 1, this.hasMore = false, this.total = 0, this.loadingMore = false, this.loadMoreFailed = false, final  Set<int> busy = const <int>{}}): _coupons = coupons,_busy = busy;
  

 final  List<CouponModel> _coupons;
 List<CouponModel> get coupons {
  if (_coupons is EqualUnmodifiableListView) return _coupons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coupons);
}

@JsonKey() final  int page;
@JsonKey() final  bool hasMore;
@JsonKey() final  int total;
@JsonKey() final  bool loadingMore;
@JsonKey() final  bool loadMoreFailed;
 final  Set<int> _busy;
@JsonKey() Set<int> get busy {
  if (_busy is EqualUnmodifiableSetView) return _busy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_busy);
}


/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponsLoadedCopyWith<CouponsLoaded> get copyWith => _$CouponsLoadedCopyWithImpl<CouponsLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'CouponsState.loaded'))
    ..add(DiagnosticsProperty('coupons', coupons))..add(DiagnosticsProperty('page', page))..add(DiagnosticsProperty('hasMore', hasMore))..add(DiagnosticsProperty('total', total))..add(DiagnosticsProperty('loadingMore', loadingMore))..add(DiagnosticsProperty('loadMoreFailed', loadMoreFailed))..add(DiagnosticsProperty('busy', busy));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsLoaded&&const DeepCollectionEquality().equals(other._coupons, _coupons)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailed, loadMoreFailed) || other.loadMoreFailed == loadMoreFailed)&&const DeepCollectionEquality().equals(other._busy, _busy));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_coupons),page,hasMore,total,loadingMore,loadMoreFailed,const DeepCollectionEquality().hash(_busy));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'CouponsState.loaded(coupons: $coupons, page: $page, hasMore: $hasMore, total: $total, loadingMore: $loadingMore, loadMoreFailed: $loadMoreFailed, busy: $busy)';
}


}

/// @nodoc
abstract mixin class $CouponsLoadedCopyWith<$Res> implements $CouponsStateCopyWith<$Res> {
  factory $CouponsLoadedCopyWith(CouponsLoaded value, $Res Function(CouponsLoaded) _then) = _$CouponsLoadedCopyWithImpl;
@useResult
$Res call({
 List<CouponModel> coupons, int page, bool hasMore, int total, bool loadingMore, bool loadMoreFailed, Set<int> busy
});




}
/// @nodoc
class _$CouponsLoadedCopyWithImpl<$Res>
    implements $CouponsLoadedCopyWith<$Res> {
  _$CouponsLoadedCopyWithImpl(this._self, this._then);

  final CouponsLoaded _self;
  final $Res Function(CouponsLoaded) _then;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? coupons = null,Object? page = null,Object? hasMore = null,Object? total = null,Object? loadingMore = null,Object? loadMoreFailed = null,Object? busy = null,}) {
  return _then(CouponsLoaded(
coupons: null == coupons ? _self._coupons : coupons // ignore: cast_nullable_to_non_nullable
as List<CouponModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailed: null == loadMoreFailed ? _self.loadMoreFailed : loadMoreFailed // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self._busy : busy // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}


}

/// @nodoc


class CouponsError with DiagnosticableTreeMixin implements CouponsState {
  const CouponsError(this.error);
  

 final  Object error;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponsErrorCopyWith<CouponsError> get copyWith => _$CouponsErrorCopyWithImpl<CouponsError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'CouponsState.error'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsError&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'CouponsState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $CouponsErrorCopyWith<$Res> implements $CouponsStateCopyWith<$Res> {
  factory $CouponsErrorCopyWith(CouponsError value, $Res Function(CouponsError) _then) = _$CouponsErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$CouponsErrorCopyWithImpl<$Res>
    implements $CouponsErrorCopyWith<$Res> {
  _$CouponsErrorCopyWithImpl(this._self, this._then);

  final CouponsError _self;
  final $Res Function(CouponsError) _then;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(CouponsError(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
