// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_product_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddProductState implements DiagnosticableTreeMixin {

/// The new photo, taken or picked; null while there is none.
 String? get imagePath;/// The edited product's photo, shown until a new one replaces it.
 String? get photoUrl;/// The live camera shows although the product has a photo.
 bool get retaking; bool get flashOn;/// A product category (GET categories); null when none is chosen.
 int? get categoryId;/// The category's name, once known.
 String? get categoryName;/// The product's tags, in order.
 List<String> get tags;/// The product (then its photo) is being sent.
 bool get saving;
/// Create a copy of AddProductState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddProductStateCopyWith<AddProductState> get copyWith => _$AddProductStateCopyWithImpl<AddProductState>(this as AddProductState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddProductState'))
    ..add(DiagnosticsProperty('imagePath', imagePath))..add(DiagnosticsProperty('photoUrl', photoUrl))..add(DiagnosticsProperty('retaking', retaking))..add(DiagnosticsProperty('flashOn', flashOn))..add(DiagnosticsProperty('categoryId', categoryId))..add(DiagnosticsProperty('categoryName', categoryName))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('saving', saving));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddProductState&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.retaking, retaking) || other.retaking == retaking)&&(identical(other.flashOn, flashOn) || other.flashOn == flashOn)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode => Object.hash(runtimeType,imagePath,photoUrl,retaking,flashOn,categoryId,categoryName,const DeepCollectionEquality().hash(tags),saving);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddProductState(imagePath: $imagePath, photoUrl: $photoUrl, retaking: $retaking, flashOn: $flashOn, categoryId: $categoryId, categoryName: $categoryName, tags: $tags, saving: $saving)';
}


}

/// @nodoc
abstract mixin class $AddProductStateCopyWith<$Res>  {
  factory $AddProductStateCopyWith(AddProductState value, $Res Function(AddProductState) _then) = _$AddProductStateCopyWithImpl;
@useResult
$Res call({
 String? imagePath, String? photoUrl, bool retaking, bool flashOn, int? categoryId, String? categoryName, List<String> tags, bool saving
});




}
/// @nodoc
class _$AddProductStateCopyWithImpl<$Res>
    implements $AddProductStateCopyWith<$Res> {
  _$AddProductStateCopyWithImpl(this._self, this._then);

  final AddProductState _self;
  final $Res Function(AddProductState) _then;

/// Create a copy of AddProductState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? imagePath = freezed,Object? photoUrl = freezed,Object? retaking = null,Object? flashOn = null,Object? categoryId = freezed,Object? categoryName = freezed,Object? tags = null,Object? saving = null,}) {
  return _then(_self.copyWith(
imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,retaking: null == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as bool,flashOn: null == flashOn ? _self.flashOn : flashOn // ignore: cast_nullable_to_non_nullable
as bool,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AddProductState].
extension AddProductStatePatterns on AddProductState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddProductState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddProductState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddProductState value)  $default,){
final _that = this;
switch (_that) {
case _AddProductState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddProductState value)?  $default,){
final _that = this;
switch (_that) {
case _AddProductState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? imagePath,  String? photoUrl,  bool retaking,  bool flashOn,  int? categoryId,  String? categoryName,  List<String> tags,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddProductState() when $default != null:
return $default(_that.imagePath,_that.photoUrl,_that.retaking,_that.flashOn,_that.categoryId,_that.categoryName,_that.tags,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? imagePath,  String? photoUrl,  bool retaking,  bool flashOn,  int? categoryId,  String? categoryName,  List<String> tags,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _AddProductState():
return $default(_that.imagePath,_that.photoUrl,_that.retaking,_that.flashOn,_that.categoryId,_that.categoryName,_that.tags,_that.saving);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? imagePath,  String? photoUrl,  bool retaking,  bool flashOn,  int? categoryId,  String? categoryName,  List<String> tags,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _AddProductState() when $default != null:
return $default(_that.imagePath,_that.photoUrl,_that.retaking,_that.flashOn,_that.categoryId,_that.categoryName,_that.tags,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _AddProductState extends AddProductState with DiagnosticableTreeMixin {
  const _AddProductState({this.imagePath, this.photoUrl, this.retaking = false, this.flashOn = false, this.categoryId, this.categoryName, final  List<String> tags = const <String>[], this.saving = false}): _tags = tags,super._();
  

/// The new photo, taken or picked; null while there is none.
@override final  String? imagePath;
/// The edited product's photo, shown until a new one replaces it.
@override final  String? photoUrl;
/// The live camera shows although the product has a photo.
@override@JsonKey() final  bool retaking;
@override@JsonKey() final  bool flashOn;
/// A product category (GET categories); null when none is chosen.
@override final  int? categoryId;
/// The category's name, once known.
@override final  String? categoryName;
/// The product's tags, in order.
 final  List<String> _tags;
/// The product's tags, in order.
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

/// The product (then its photo) is being sent.
@override@JsonKey() final  bool saving;

/// Create a copy of AddProductState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddProductStateCopyWith<_AddProductState> get copyWith => __$AddProductStateCopyWithImpl<_AddProductState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddProductState'))
    ..add(DiagnosticsProperty('imagePath', imagePath))..add(DiagnosticsProperty('photoUrl', photoUrl))..add(DiagnosticsProperty('retaking', retaking))..add(DiagnosticsProperty('flashOn', flashOn))..add(DiagnosticsProperty('categoryId', categoryId))..add(DiagnosticsProperty('categoryName', categoryName))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('saving', saving));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddProductState&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.retaking, retaking) || other.retaking == retaking)&&(identical(other.flashOn, flashOn) || other.flashOn == flashOn)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode => Object.hash(runtimeType,imagePath,photoUrl,retaking,flashOn,categoryId,categoryName,const DeepCollectionEquality().hash(_tags),saving);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddProductState(imagePath: $imagePath, photoUrl: $photoUrl, retaking: $retaking, flashOn: $flashOn, categoryId: $categoryId, categoryName: $categoryName, tags: $tags, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$AddProductStateCopyWith<$Res> implements $AddProductStateCopyWith<$Res> {
  factory _$AddProductStateCopyWith(_AddProductState value, $Res Function(_AddProductState) _then) = __$AddProductStateCopyWithImpl;
@override @useResult
$Res call({
 String? imagePath, String? photoUrl, bool retaking, bool flashOn, int? categoryId, String? categoryName, List<String> tags, bool saving
});




}
/// @nodoc
class __$AddProductStateCopyWithImpl<$Res>
    implements _$AddProductStateCopyWith<$Res> {
  __$AddProductStateCopyWithImpl(this._self, this._then);

  final _AddProductState _self;
  final $Res Function(_AddProductState) _then;

/// Create a copy of AddProductState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? imagePath = freezed,Object? photoUrl = freezed,Object? retaking = null,Object? flashOn = null,Object? categoryId = freezed,Object? categoryName = freezed,Object? tags = null,Object? saving = null,}) {
  return _then(_AddProductState(
imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,retaking: null == retaking ? _self.retaking : retaking // ignore: cast_nullable_to_non_nullable
as bool,flashOn: null == flashOn ? _self.flashOn : flashOn // ignore: cast_nullable_to_non_nullable
as bool,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
