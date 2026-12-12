// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'support_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupportState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SupportState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SupportState()';
}


}

/// @nodoc
class $SupportStateCopyWith<$Res>  {
$SupportStateCopyWith(SupportState _, $Res Function(SupportState) __);
}


/// Adds pattern-matching-related methods to [SupportState].
extension SupportStatePatterns on SupportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SupportInitial value)?  initial,TResult Function( SupportLoading value)?  loading,TResult Function( SupportLoaded value)?  loaded,TResult Function( SupportError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial(_that);case SupportLoading() when loading != null:
return loading(_that);case SupportLoaded() when loaded != null:
return loaded(_that);case SupportError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SupportInitial value)  initial,required TResult Function( SupportLoading value)  loading,required TResult Function( SupportLoaded value)  loaded,required TResult Function( SupportError value)  error,}){
final _that = this;
switch (_that) {
case SupportInitial():
return initial(_that);case SupportLoading():
return loading(_that);case SupportLoaded():
return loaded(_that);case SupportError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SupportInitial value)?  initial,TResult? Function( SupportLoading value)?  loading,TResult? Function( SupportLoaded value)?  loaded,TResult? Function( SupportError value)?  error,}){
final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial(_that);case SupportLoading() when loading != null:
return loading(_that);case SupportLoaded() when loaded != null:
return loaded(_that);case SupportError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<SupportRequestModel> requests,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)?  loaded,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial();case SupportLoading() when loading != null:
return loading();case SupportLoaded() when loaded != null:
return loaded(_that.requests,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case SupportError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<SupportRequestModel> requests,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)  loaded,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case SupportInitial():
return initial();case SupportLoading():
return loading();case SupportLoaded():
return loaded(_that.requests,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case SupportError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<SupportRequestModel> requests,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)?  loaded,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial();case SupportLoading() when loading != null:
return loading();case SupportLoaded() when loaded != null:
return loaded(_that.requests,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case SupportError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class SupportInitial with DiagnosticableTreeMixin implements SupportState {
  const SupportInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SupportState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SupportState.initial()';
}


}




/// @nodoc


class SupportLoading with DiagnosticableTreeMixin implements SupportState {
  const SupportLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SupportState.loading'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SupportState.loading()';
}


}




/// @nodoc


class SupportLoaded with DiagnosticableTreeMixin implements SupportState {
  const SupportLoaded({required final  List<SupportRequestModel> requests, required this.page, required this.hasMore, required this.total, this.loadingMore = false, this.loadMoreFailed = false}): _requests = requests;
  

 final  List<SupportRequestModel> _requests;
 List<SupportRequestModel> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

 final  int page;
 final  bool hasMore;
 final  int total;
@JsonKey() final  bool loadingMore;
@JsonKey() final  bool loadMoreFailed;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportLoadedCopyWith<SupportLoaded> get copyWith => _$SupportLoadedCopyWithImpl<SupportLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SupportState.loaded'))
    ..add(DiagnosticsProperty('requests', requests))..add(DiagnosticsProperty('page', page))..add(DiagnosticsProperty('hasMore', hasMore))..add(DiagnosticsProperty('total', total))..add(DiagnosticsProperty('loadingMore', loadingMore))..add(DiagnosticsProperty('loadMoreFailed', loadMoreFailed));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportLoaded&&const DeepCollectionEquality().equals(other._requests, _requests)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailed, loadMoreFailed) || other.loadMoreFailed == loadMoreFailed));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_requests),page,hasMore,total,loadingMore,loadMoreFailed);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SupportState.loaded(requests: $requests, page: $page, hasMore: $hasMore, total: $total, loadingMore: $loadingMore, loadMoreFailed: $loadMoreFailed)';
}


}

/// @nodoc
abstract mixin class $SupportLoadedCopyWith<$Res> implements $SupportStateCopyWith<$Res> {
  factory $SupportLoadedCopyWith(SupportLoaded value, $Res Function(SupportLoaded) _then) = _$SupportLoadedCopyWithImpl;
@useResult
$Res call({
 List<SupportRequestModel> requests, int page, bool hasMore, int total, bool loadingMore, bool loadMoreFailed
});




}
/// @nodoc
class _$SupportLoadedCopyWithImpl<$Res>
    implements $SupportLoadedCopyWith<$Res> {
  _$SupportLoadedCopyWithImpl(this._self, this._then);

  final SupportLoaded _self;
  final $Res Function(SupportLoaded) _then;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requests = null,Object? page = null,Object? hasMore = null,Object? total = null,Object? loadingMore = null,Object? loadMoreFailed = null,}) {
  return _then(SupportLoaded(
requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<SupportRequestModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailed: null == loadMoreFailed ? _self.loadMoreFailed : loadMoreFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SupportError with DiagnosticableTreeMixin implements SupportState {
  const SupportError(this.error);
  

 final  Object error;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportErrorCopyWith<SupportError> get copyWith => _$SupportErrorCopyWithImpl<SupportError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'SupportState.error'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportError&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'SupportState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $SupportErrorCopyWith<$Res> implements $SupportStateCopyWith<$Res> {
  factory $SupportErrorCopyWith(SupportError value, $Res Function(SupportError) _then) = _$SupportErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$SupportErrorCopyWithImpl<$Res>
    implements $SupportErrorCopyWith<$Res> {
  _$SupportErrorCopyWithImpl(this._self, this._then);

  final SupportError _self;
  final $Res Function(SupportError) _then;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(SupportError(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
