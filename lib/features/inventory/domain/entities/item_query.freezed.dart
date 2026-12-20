// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemQuery {

 String get search; String? get categoryId; bool get lowStockOnly;
/// Create a copy of ItemQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemQueryCopyWith<ItemQuery> get copyWith => _$ItemQueryCopyWithImpl<ItemQuery>(this as ItemQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemQuery&&(identical(other.search, _this.search) || other.search == _this.search)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.lowStockOnly, _this.lowStockOnly) || other.lowStockOnly == _this.lowStockOnly));
}


@override
int get hashCode {
  final _this = this as ItemQuery;
  return Object.hash(runtimeType,_this.search,_this.categoryId,_this.lowStockOnly);
}

@override
String toString() {
  final _this = this as ItemQuery;
  return 'ItemQuery(search: ${_this.search}, categoryId: ${_this.categoryId}, lowStockOnly: ${_this.lowStockOnly})';
}


}

/// @nodoc
abstract mixin class $ItemQueryCopyWith<$Res>  {
  factory $ItemQueryCopyWith(ItemQuery value, $Res Function(ItemQuery) _then) = _$ItemQueryCopyWithImpl;
@useResult
$Res call({
 String search, String? categoryId, bool lowStockOnly
});




}
/// @nodoc
class _$ItemQueryCopyWithImpl<$Res>
    implements $ItemQueryCopyWith<$Res> {
  _$ItemQueryCopyWithImpl(this._self, this._then);

  final ItemQuery _self;
  final $Res Function(ItemQuery) _then;

/// Create a copy of ItemQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? search = null,Object? categoryId = freezed,Object? lowStockOnly = null,}) {
  return _then(ItemQuery(
search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,lowStockOnly: null == lowStockOnly ? _self.lowStockOnly : lowStockOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemQuery].
extension ItemQueryPatterns on ItemQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemQuery value)  $default,){
final _that = this;
switch (_that) {
case _ItemQuery():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemQuery value)?  $default,){
final _that = this;
switch (_that) {
case _ItemQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String search,  String? categoryId,  bool lowStockOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemQuery() when $default != null:
return $default(_that.search,_that.categoryId,_that.lowStockOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String search,  String? categoryId,  bool lowStockOnly)  $default,) {final _that = this;
switch (_that) {
case _ItemQuery():
return $default(_that.search,_that.categoryId,_that.lowStockOnly);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String search,  String? categoryId,  bool lowStockOnly)?  $default,) {final _that = this;
switch (_that) {
case _ItemQuery() when $default != null:
return $default(_that.search,_that.categoryId,_that.lowStockOnly);case _:
  return null;

}
}

}

/// @nodoc


class _ItemQuery extends ItemQuery {
  const _ItemQuery({this.search = '', this.categoryId, this.lowStockOnly = false}): super._();
  

@override@JsonKey() final  String search;
@override final  String? categoryId;
@override@JsonKey() final  bool lowStockOnly;

/// Create a copy of ItemQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemQueryCopyWith<_ItemQuery> get copyWith => __$ItemQueryCopyWithImpl<_ItemQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemQuery&&(identical(other.search, search) || other.search == search)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.lowStockOnly, lowStockOnly) || other.lowStockOnly == lowStockOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,search,categoryId,lowStockOnly);
}

@override
String toString() {
    return 'ItemQuery(search: $search, categoryId: $categoryId, lowStockOnly: $lowStockOnly)';
}


}

/// @nodoc
abstract mixin class _$ItemQueryCopyWith<$Res> implements $ItemQueryCopyWith<$Res> {
  factory _$ItemQueryCopyWith(_ItemQuery value, $Res Function(_ItemQuery) _then) = __$ItemQueryCopyWithImpl;
@override @useResult
$Res call({
 String search, String? categoryId, bool lowStockOnly
});




}
/// @nodoc
class __$ItemQueryCopyWithImpl<$Res>
    implements _$ItemQueryCopyWith<$Res> {
  __$ItemQueryCopyWithImpl(this._self, this._then);

  final _ItemQuery _self;
  final $Res Function(_ItemQuery) _then;

/// Create a copy of ItemQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? search = null,Object? categoryId = freezed,Object? lowStockOnly = null,}) {
  return _then(_ItemQuery(
search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,lowStockOnly: null == lowStockOnly ? _self.lowStockOnly : lowStockOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
