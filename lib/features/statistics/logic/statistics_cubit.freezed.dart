// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'statistics_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StatisticsState implements DiagnosticableTreeMixin {

 StatisticsFilterModel get filter;
/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatisticsStateCopyWith<StatisticsState> get copyWith => _$StatisticsStateCopyWithImpl<StatisticsState>(this as StatisticsState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StatisticsState'))
    ..add(DiagnosticsProperty('filter', filter));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatisticsState&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,filter);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StatisticsState(filter: $filter)';
}


}

/// @nodoc
abstract mixin class $StatisticsStateCopyWith<$Res>  {
  factory $StatisticsStateCopyWith(StatisticsState value, $Res Function(StatisticsState) _then) = _$StatisticsStateCopyWithImpl;
@useResult
$Res call({
 StatisticsFilterModel filter
});




}
/// @nodoc
class _$StatisticsStateCopyWithImpl<$Res>
    implements $StatisticsStateCopyWith<$Res> {
  _$StatisticsStateCopyWithImpl(this._self, this._then);

  final StatisticsState _self;
  final $Res Function(StatisticsState) _then;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,}) {
  return _then(_self.copyWith(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as StatisticsFilterModel,
  ));
}

}


/// Adds pattern-matching-related methods to [StatisticsState].
extension StatisticsStatePatterns on StatisticsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StatisticsLoading value)?  loading,TResult Function( StatisticsLoaded value)?  loaded,TResult Function( StatisticsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StatisticsLoading() when loading != null:
return loading(_that);case StatisticsLoaded() when loaded != null:
return loaded(_that);case StatisticsError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StatisticsLoading value)  loading,required TResult Function( StatisticsLoaded value)  loaded,required TResult Function( StatisticsError value)  error,}){
final _that = this;
switch (_that) {
case StatisticsLoading():
return loading(_that);case StatisticsLoaded():
return loaded(_that);case StatisticsError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StatisticsLoading value)?  loading,TResult? Function( StatisticsLoaded value)?  loaded,TResult? Function( StatisticsError value)?  error,}){
final _that = this;
switch (_that) {
case StatisticsLoading() when loading != null:
return loading(_that);case StatisticsLoaded() when loaded != null:
return loaded(_that);case StatisticsError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( StatisticsFilterModel filter)?  loading,TResult Function( StatisticsFilterModel filter,  StatisticsModel statistics,  List<StatisticsRowModel> rows,  int page,  bool hasMore,  bool loadingMore,  bool loadMoreFailed,  bool reloading)?  loaded,TResult Function( StatisticsFilterModel filter,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StatisticsLoading() when loading != null:
return loading(_that.filter);case StatisticsLoaded() when loaded != null:
return loaded(_that.filter,_that.statistics,_that.rows,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailed,_that.reloading);case StatisticsError() when error != null:
return error(_that.filter,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( StatisticsFilterModel filter)  loading,required TResult Function( StatisticsFilterModel filter,  StatisticsModel statistics,  List<StatisticsRowModel> rows,  int page,  bool hasMore,  bool loadingMore,  bool loadMoreFailed,  bool reloading)  loaded,required TResult Function( StatisticsFilterModel filter,  Object error)  error,}) {final _that = this;
switch (_that) {
case StatisticsLoading():
return loading(_that.filter);case StatisticsLoaded():
return loaded(_that.filter,_that.statistics,_that.rows,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailed,_that.reloading);case StatisticsError():
return error(_that.filter,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( StatisticsFilterModel filter)?  loading,TResult? Function( StatisticsFilterModel filter,  StatisticsModel statistics,  List<StatisticsRowModel> rows,  int page,  bool hasMore,  bool loadingMore,  bool loadMoreFailed,  bool reloading)?  loaded,TResult? Function( StatisticsFilterModel filter,  Object error)?  error,}) {final _that = this;
switch (_that) {
case StatisticsLoading() when loading != null:
return loading(_that.filter);case StatisticsLoaded() when loaded != null:
return loaded(_that.filter,_that.statistics,_that.rows,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailed,_that.reloading);case StatisticsError() when error != null:
return error(_that.filter,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class StatisticsLoading with DiagnosticableTreeMixin implements StatisticsState {
  const StatisticsLoading({required this.filter});
  

@override final  StatisticsFilterModel filter;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatisticsLoadingCopyWith<StatisticsLoading> get copyWith => _$StatisticsLoadingCopyWithImpl<StatisticsLoading>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StatisticsState.loading'))
    ..add(DiagnosticsProperty('filter', filter));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatisticsLoading&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,filter);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StatisticsState.loading(filter: $filter)';
}


}

/// @nodoc
abstract mixin class $StatisticsLoadingCopyWith<$Res> implements $StatisticsStateCopyWith<$Res> {
  factory $StatisticsLoadingCopyWith(StatisticsLoading value, $Res Function(StatisticsLoading) _then) = _$StatisticsLoadingCopyWithImpl;
@override @useResult
$Res call({
 StatisticsFilterModel filter
});




}
/// @nodoc
class _$StatisticsLoadingCopyWithImpl<$Res>
    implements $StatisticsLoadingCopyWith<$Res> {
  _$StatisticsLoadingCopyWithImpl(this._self, this._then);

  final StatisticsLoading _self;
  final $Res Function(StatisticsLoading) _then;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(StatisticsLoading(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as StatisticsFilterModel,
  ));
}


}

/// @nodoc


class StatisticsLoaded with DiagnosticableTreeMixin implements StatisticsState {
  const StatisticsLoaded({required this.filter, required this.statistics, final  List<StatisticsRowModel> rows = const [], this.page = 1, this.hasMore = false, this.loadingMore = false, this.loadMoreFailed = false, this.reloading = false}): _rows = rows;
  

@override final  StatisticsFilterModel filter;
 final  StatisticsModel statistics;
 final  List<StatisticsRowModel> _rows;
@JsonKey() List<StatisticsRowModel> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@JsonKey() final  int page;
@JsonKey() final  bool hasMore;
@JsonKey() final  bool loadingMore;
@JsonKey() final  bool loadMoreFailed;
@JsonKey() final  bool reloading;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatisticsLoadedCopyWith<StatisticsLoaded> get copyWith => _$StatisticsLoadedCopyWithImpl<StatisticsLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StatisticsState.loaded'))
    ..add(DiagnosticsProperty('filter', filter))..add(DiagnosticsProperty('statistics', statistics))..add(DiagnosticsProperty('rows', rows))..add(DiagnosticsProperty('page', page))..add(DiagnosticsProperty('hasMore', hasMore))..add(DiagnosticsProperty('loadingMore', loadingMore))..add(DiagnosticsProperty('loadMoreFailed', loadMoreFailed))..add(DiagnosticsProperty('reloading', reloading));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatisticsLoaded&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.statistics, statistics) || other.statistics == statistics)&&const DeepCollectionEquality().equals(other._rows, _rows)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailed, loadMoreFailed) || other.loadMoreFailed == loadMoreFailed)&&(identical(other.reloading, reloading) || other.reloading == reloading));
}


@override
int get hashCode => Object.hash(runtimeType,filter,statistics,const DeepCollectionEquality().hash(_rows),page,hasMore,loadingMore,loadMoreFailed,reloading);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StatisticsState.loaded(filter: $filter, statistics: $statistics, rows: $rows, page: $page, hasMore: $hasMore, loadingMore: $loadingMore, loadMoreFailed: $loadMoreFailed, reloading: $reloading)';
}


}

/// @nodoc
abstract mixin class $StatisticsLoadedCopyWith<$Res> implements $StatisticsStateCopyWith<$Res> {
  factory $StatisticsLoadedCopyWith(StatisticsLoaded value, $Res Function(StatisticsLoaded) _then) = _$StatisticsLoadedCopyWithImpl;
@override @useResult
$Res call({
 StatisticsFilterModel filter, StatisticsModel statistics, List<StatisticsRowModel> rows, int page, bool hasMore, bool loadingMore, bool loadMoreFailed, bool reloading
});




}
/// @nodoc
class _$StatisticsLoadedCopyWithImpl<$Res>
    implements $StatisticsLoadedCopyWith<$Res> {
  _$StatisticsLoadedCopyWithImpl(this._self, this._then);

  final StatisticsLoaded _self;
  final $Res Function(StatisticsLoaded) _then;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? statistics = null,Object? rows = null,Object? page = null,Object? hasMore = null,Object? loadingMore = null,Object? loadMoreFailed = null,Object? reloading = null,}) {
  return _then(StatisticsLoaded(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as StatisticsFilterModel,statistics: null == statistics ? _self.statistics : statistics // ignore: cast_nullable_to_non_nullable
as StatisticsModel,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<StatisticsRowModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailed: null == loadMoreFailed ? _self.loadMoreFailed : loadMoreFailed // ignore: cast_nullable_to_non_nullable
as bool,reloading: null == reloading ? _self.reloading : reloading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class StatisticsError with DiagnosticableTreeMixin implements StatisticsState {
  const StatisticsError({required this.filter, required this.error});
  

@override final  StatisticsFilterModel filter;
 final  Object error;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatisticsErrorCopyWith<StatisticsError> get copyWith => _$StatisticsErrorCopyWithImpl<StatisticsError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StatisticsState.error'))
    ..add(DiagnosticsProperty('filter', filter))..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatisticsError&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StatisticsState.error(filter: $filter, error: $error)';
}


}

/// @nodoc
abstract mixin class $StatisticsErrorCopyWith<$Res> implements $StatisticsStateCopyWith<$Res> {
  factory $StatisticsErrorCopyWith(StatisticsError value, $Res Function(StatisticsError) _then) = _$StatisticsErrorCopyWithImpl;
@override @useResult
$Res call({
 StatisticsFilterModel filter, Object error
});




}
/// @nodoc
class _$StatisticsErrorCopyWithImpl<$Res>
    implements $StatisticsErrorCopyWith<$Res> {
  _$StatisticsErrorCopyWithImpl(this._self, this._then);

  final StatisticsError _self;
  final $Res Function(StatisticsError) _then;

/// Create a copy of StatisticsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? error = null,}) {
  return _then(StatisticsError(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as StatisticsFilterModel,error: null == error ? _self.error : error ,
  ));
}


}

// dart format on
