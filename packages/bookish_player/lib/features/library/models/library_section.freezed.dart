// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_section.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibrarySection {

 List<Audiobook> get books; String get title; LibrarySectionLabel? get label;
/// Create a copy of LibrarySection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibrarySectionCopyWith<LibrarySection> get copyWith => _$LibrarySectionCopyWithImpl<LibrarySection>(this as LibrarySection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibrarySection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibrarySection&&const DeepCollectionEquality().equals(other.books, _this.books)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as LibrarySection;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.books),_this.title,_this.label);
}

@override
String toString() {
  final _this = this as LibrarySection;
  return 'LibrarySection(books: ${_this.books}, title: ${_this.title}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $LibrarySectionCopyWith<$Res>  {
  factory $LibrarySectionCopyWith(LibrarySection value, $Res Function(LibrarySection) _then) = _$LibrarySectionCopyWithImpl;
@useResult
$Res call({
 List<Audiobook> books, String title, LibrarySectionLabel? label
});




}
/// @nodoc
class _$LibrarySectionCopyWithImpl<$Res>
    implements $LibrarySectionCopyWith<$Res> {
  _$LibrarySectionCopyWithImpl(this._self, this._then);

  final LibrarySection _self;
  final $Res Function(LibrarySection) _then;

/// Create a copy of LibrarySection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? books = null,Object? title = null,Object? label = freezed,}) {
  return _then(LibrarySection(
books: null == books ? _self.books : books // ignore: cast_nullable_to_non_nullable
as List<Audiobook>,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LibrarySectionLabel?,
  ));
}

}


/// Adds pattern-matching-related methods to [LibrarySection].
extension LibrarySectionPatterns on LibrarySection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibrarySection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibrarySection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibrarySection value)  $default,){
final _that = this;
switch (_that) {
case _LibrarySection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibrarySection value)?  $default,){
final _that = this;
switch (_that) {
case _LibrarySection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Audiobook> books,  String title,  LibrarySectionLabel? label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibrarySection() when $default != null:
return $default(_that.books,_that.title,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Audiobook> books,  String title,  LibrarySectionLabel? label)  $default,) {final _that = this;
switch (_that) {
case _LibrarySection():
return $default(_that.books,_that.title,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Audiobook> books,  String title,  LibrarySectionLabel? label)?  $default,) {final _that = this;
switch (_that) {
case _LibrarySection() when $default != null:
return $default(_that.books,_that.title,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _LibrarySection implements LibrarySection {
  const _LibrarySection({required  List<Audiobook> books, this.title = '', this.label}): _books = books;
  

 final  List<Audiobook> _books;
@override List<Audiobook> get books {
  if (_books is EqualUnmodifiableListView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_books);
}

@override@JsonKey() final  String title;
@override final  LibrarySectionLabel? label;

/// Create a copy of LibrarySection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibrarySectionCopyWith<_LibrarySection> get copyWith => __$LibrarySectionCopyWithImpl<_LibrarySection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibrarySection&&const DeepCollectionEquality().equals(other.books, _books)&&(identical(other.title, title) || other.title == title)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_books),title,label);
}

@override
String toString() {
    return 'LibrarySection(books: $books, title: $title, label: $label)';
}


}

/// @nodoc
abstract mixin class _$LibrarySectionCopyWith<$Res> implements $LibrarySectionCopyWith<$Res> {
  factory _$LibrarySectionCopyWith(_LibrarySection value, $Res Function(_LibrarySection) _then) = __$LibrarySectionCopyWithImpl;
@override @useResult
$Res call({
 List<Audiobook> books, String title, LibrarySectionLabel? label
});




}
/// @nodoc
class __$LibrarySectionCopyWithImpl<$Res>
    implements _$LibrarySectionCopyWith<$Res> {
  __$LibrarySectionCopyWithImpl(this._self, this._then);

  final _LibrarySection _self;
  final $Res Function(_LibrarySection) _then;

/// Create a copy of LibrarySection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? books = null,Object? title = null,Object? label = freezed,}) {
  return _then(_LibrarySection(
books: null == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as List<Audiobook>,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LibrarySectionLabel?,
  ));
}


}

// dart format on
