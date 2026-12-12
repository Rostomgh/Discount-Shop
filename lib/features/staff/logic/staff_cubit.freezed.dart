// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StaffState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffState'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffState()';
}


}

/// @nodoc
class $StaffStateCopyWith<$Res>  {
$StaffStateCopyWith(StaffState _, $Res Function(StaffState) __);
}


/// Adds pattern-matching-related methods to [StaffState].
extension StaffStatePatterns on StaffState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StaffInitial value)?  initial,TResult Function( StaffLoading value)?  loading,TResult Function( StaffLoaded value)?  loaded,TResult Function( StaffError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StaffInitial() when initial != null:
return initial(_that);case StaffLoading() when loading != null:
return loading(_that);case StaffLoaded() when loaded != null:
return loaded(_that);case StaffError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StaffInitial value)  initial,required TResult Function( StaffLoading value)  loading,required TResult Function( StaffLoaded value)  loaded,required TResult Function( StaffError value)  error,}){
final _that = this;
switch (_that) {
case StaffInitial():
return initial(_that);case StaffLoading():
return loading(_that);case StaffLoaded():
return loaded(_that);case StaffError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StaffInitial value)?  initial,TResult? Function( StaffLoading value)?  loading,TResult? Function( StaffLoaded value)?  loaded,TResult? Function( StaffError value)?  error,}){
final _that = this;
switch (_that) {
case StaffInitial() when initial != null:
return initial(_that);case StaffLoading() when loading != null:
return loading(_that);case StaffLoaded() when loaded != null:
return loaded(_that);case StaffError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<StaffModel> members,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)?  loaded,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StaffInitial() when initial != null:
return initial();case StaffLoading() when loading != null:
return loading();case StaffLoaded() when loaded != null:
return loaded(_that.members,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case StaffError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<StaffModel> members,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)  loaded,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case StaffInitial():
return initial();case StaffLoading():
return loading();case StaffLoaded():
return loaded(_that.members,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case StaffError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<StaffModel> members,  int page,  bool hasMore,  int total,  bool loadingMore,  bool loadMoreFailed)?  loaded,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case StaffInitial() when initial != null:
return initial();case StaffLoading() when loading != null:
return loading();case StaffLoaded() when loaded != null:
return loaded(_that.members,_that.page,_that.hasMore,_that.total,_that.loadingMore,_that.loadMoreFailed);case StaffError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class StaffInitial with DiagnosticableTreeMixin implements StaffState {
  const StaffInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffState.initial'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffState.initial()';
}


}




/// @nodoc


class StaffLoading with DiagnosticableTreeMixin implements StaffState {
  const StaffLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffState.loading'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffState.loading()';
}


}




/// @nodoc


class StaffLoaded with DiagnosticableTreeMixin implements StaffState {
  const StaffLoaded({required final  List<StaffModel> members, required this.page, required this.hasMore, required this.total, this.loadingMore = false, this.loadMoreFailed = false}): _members = members;
  

 final  List<StaffModel> _members;
 List<StaffModel> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

 final  int page;
 final  bool hasMore;
 final  int total;
@JsonKey() final  bool loadingMore;
@JsonKey() final  bool loadMoreFailed;

/// Create a copy of StaffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffLoadedCopyWith<StaffLoaded> get copyWith => _$StaffLoadedCopyWithImpl<StaffLoaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffState.loaded'))
    ..add(DiagnosticsProperty('members', members))..add(DiagnosticsProperty('page', page))..add(DiagnosticsProperty('hasMore', hasMore))..add(DiagnosticsProperty('total', total))..add(DiagnosticsProperty('loadingMore', loadingMore))..add(DiagnosticsProperty('loadMoreFailed', loadMoreFailed));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffLoaded&&const DeepCollectionEquality().equals(other._members, _members)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailed, loadMoreFailed) || other.loadMoreFailed == loadMoreFailed));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_members),page,hasMore,total,loadingMore,loadMoreFailed);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffState.loaded(members: $members, page: $page, hasMore: $hasMore, total: $total, loadingMore: $loadingMore, loadMoreFailed: $loadMoreFailed)';
}


}

/// @nodoc
abstract mixin class $StaffLoadedCopyWith<$Res> implements $StaffStateCopyWith<$Res> {
  factory $StaffLoadedCopyWith(StaffLoaded value, $Res Function(StaffLoaded) _then) = _$StaffLoadedCopyWithImpl;
@useResult
$Res call({
 List<StaffModel> members, int page, bool hasMore, int total, bool loadingMore, bool loadMoreFailed
});




}
/// @nodoc
class _$StaffLoadedCopyWithImpl<$Res>
    implements $StaffLoadedCopyWith<$Res> {
  _$StaffLoadedCopyWithImpl(this._self, this._then);

  final StaffLoaded _self;
  final $Res Function(StaffLoaded) _then;

/// Create a copy of StaffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? members = null,Object? page = null,Object? hasMore = null,Object? total = null,Object? loadingMore = null,Object? loadMoreFailed = null,}) {
  return _then(StaffLoaded(
members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<StaffModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailed: null == loadMoreFailed ? _self.loadMoreFailed : loadMoreFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class StaffError with DiagnosticableTreeMixin implements StaffState {
  const StaffError(this.error);
  

 final  Object error;

/// Create a copy of StaffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffErrorCopyWith<StaffError> get copyWith => _$StaffErrorCopyWithImpl<StaffError>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StaffState.error'))
    ..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffError&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(error));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StaffState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $StaffErrorCopyWith<$Res> implements $StaffStateCopyWith<$Res> {
  factory $StaffErrorCopyWith(StaffError value, $Res Function(StaffError) _then) = _$StaffErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$StaffErrorCopyWithImpl<$Res>
    implements $StaffErrorCopyWith<$Res> {
  _$StaffErrorCopyWithImpl(this._self, this._then);

  final StaffError _self;
  final $Res Function(StaffError) _then;

/// Create a copy of StaffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(StaffError(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
