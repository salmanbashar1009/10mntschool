// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_board_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeActionError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeActionError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoticeActionError()';
}


}

/// @nodoc
class $NoticeActionErrorCopyWith<$Res>  {
$NoticeActionErrorCopyWith(NoticeActionError _, $Res Function(NoticeActionError) __);
}


/// Adds pattern-matching-related methods to [NoticeActionError].
extension NoticeActionErrorPatterns on NoticeActionError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MarkSingleReadError value)?  markSingleRead,TResult Function( MarkAllReadError value)?  markAllRead,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MarkSingleReadError() when markSingleRead != null:
return markSingleRead(_that);case MarkAllReadError() when markAllRead != null:
return markAllRead(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MarkSingleReadError value)  markSingleRead,required TResult Function( MarkAllReadError value)  markAllRead,}){
final _that = this;
switch (_that) {
case MarkSingleReadError():
return markSingleRead(_that);case MarkAllReadError():
return markAllRead(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MarkSingleReadError value)?  markSingleRead,TResult? Function( MarkAllReadError value)?  markAllRead,}){
final _that = this;
switch (_that) {
case MarkSingleReadError() when markSingleRead != null:
return markSingleRead(_that);case MarkAllReadError() when markAllRead != null:
return markAllRead(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String noticeId)?  markSingleRead,TResult Function()?  markAllRead,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MarkSingleReadError() when markSingleRead != null:
return markSingleRead(_that.noticeId);case MarkAllReadError() when markAllRead != null:
return markAllRead();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String noticeId)  markSingleRead,required TResult Function()  markAllRead,}) {final _that = this;
switch (_that) {
case MarkSingleReadError():
return markSingleRead(_that.noticeId);case MarkAllReadError():
return markAllRead();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String noticeId)?  markSingleRead,TResult? Function()?  markAllRead,}) {final _that = this;
switch (_that) {
case MarkSingleReadError() when markSingleRead != null:
return markSingleRead(_that.noticeId);case MarkAllReadError() when markAllRead != null:
return markAllRead();case _:
  return null;

}
}

}

/// @nodoc


class MarkSingleReadError implements NoticeActionError {
  const MarkSingleReadError({required this.noticeId});
  

 final  String noticeId;

/// Create a copy of NoticeActionError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkSingleReadErrorCopyWith<MarkSingleReadError> get copyWith => _$MarkSingleReadErrorCopyWithImpl<MarkSingleReadError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkSingleReadError&&(identical(other.noticeId, noticeId) || other.noticeId == noticeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,noticeId);
}

@override
String toString() {
    return 'NoticeActionError.markSingleRead(noticeId: $noticeId)';
}


}

/// @nodoc
abstract mixin class $MarkSingleReadErrorCopyWith<$Res> implements $NoticeActionErrorCopyWith<$Res> {
  factory $MarkSingleReadErrorCopyWith(MarkSingleReadError value, $Res Function(MarkSingleReadError) _then) = _$MarkSingleReadErrorCopyWithImpl;
@useResult
$Res call({
 String noticeId
});




}
/// @nodoc
class _$MarkSingleReadErrorCopyWithImpl<$Res>
    implements $MarkSingleReadErrorCopyWith<$Res> {
  _$MarkSingleReadErrorCopyWithImpl(this._self, this._then);

  final MarkSingleReadError _self;
  final $Res Function(MarkSingleReadError) _then;

/// Create a copy of NoticeActionError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noticeId = null,}) {
  return _then(MarkSingleReadError(
noticeId: null == noticeId ? _self.noticeId : noticeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class MarkAllReadError implements NoticeActionError {
  const MarkAllReadError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkAllReadError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoticeActionError.markAllRead()';
}


}




/// @nodoc
mixin _$NoticeBoardState {

 List<NoticeEntity> get notices; NoticeFilter get activeFilter; String? get expandedNoticeId; Set<String> get pendingReadIds; bool get isMarkingAllRead; NoticeActionError? get snackbarError;
/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeBoardStateCopyWith<NoticeBoardState> get copyWith => _$NoticeBoardStateCopyWithImpl<NoticeBoardState>(this as NoticeBoardState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeBoardState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeBoardState&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.activeFilter, _this.activeFilter) || other.activeFilter == _this.activeFilter)&&(identical(other.expandedNoticeId, _this.expandedNoticeId) || other.expandedNoticeId == _this.expandedNoticeId)&&const DeepCollectionEquality().equals(other.pendingReadIds, _this.pendingReadIds)&&(identical(other.isMarkingAllRead, _this.isMarkingAllRead) || other.isMarkingAllRead == _this.isMarkingAllRead)&&(identical(other.snackbarError, _this.snackbarError) || other.snackbarError == _this.snackbarError));
}


@override
int get hashCode {
  final _this = this as NoticeBoardState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notices),_this.activeFilter,_this.expandedNoticeId,const DeepCollectionEquality().hash(_this.pendingReadIds),_this.isMarkingAllRead,_this.snackbarError);
}

@override
String toString() {
  final _this = this as NoticeBoardState;
  return 'NoticeBoardState(notices: ${_this.notices}, activeFilter: ${_this.activeFilter}, expandedNoticeId: ${_this.expandedNoticeId}, pendingReadIds: ${_this.pendingReadIds}, isMarkingAllRead: ${_this.isMarkingAllRead}, snackbarError: ${_this.snackbarError})';
}


}

/// @nodoc
abstract mixin class $NoticeBoardStateCopyWith<$Res>  {
  factory $NoticeBoardStateCopyWith(NoticeBoardState value, $Res Function(NoticeBoardState) _then) = _$NoticeBoardStateCopyWithImpl;
@useResult
$Res call({
 List<NoticeEntity> notices, NoticeFilter activeFilter, String? expandedNoticeId, Set<String> pendingReadIds, bool isMarkingAllRead, NoticeActionError? snackbarError
});


$NoticeActionErrorCopyWith<$Res>? get snackbarError;

}
/// @nodoc
class _$NoticeBoardStateCopyWithImpl<$Res>
    implements $NoticeBoardStateCopyWith<$Res> {
  _$NoticeBoardStateCopyWithImpl(this._self, this._then);

  final NoticeBoardState _self;
  final $Res Function(NoticeBoardState) _then;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? activeFilter = null,Object? expandedNoticeId = freezed,Object? pendingReadIds = null,Object? isMarkingAllRead = null,Object? snackbarError = freezed,}) {
  return _then(NoticeBoardState(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeEntity>,activeFilter: null == activeFilter ? _self.activeFilter : activeFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,pendingReadIds: null == pendingReadIds ? _self.pendingReadIds : pendingReadIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,snackbarError: freezed == snackbarError ? _self.snackbarError : snackbarError // ignore: cast_nullable_to_non_nullable
as NoticeActionError?,
  ));
}
/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticeActionErrorCopyWith<$Res>? get snackbarError {
    if (_self.snackbarError == null) {
    return null;
  }

  return $NoticeActionErrorCopyWith<$Res>(_self.snackbarError!, (value) {
    return _then(_self.copyWith(snackbarError: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoticeBoardState].
extension NoticeBoardStatePatterns on NoticeBoardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeBoardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeBoardState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeBoardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeBoardState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NoticeEntity> notices,  NoticeFilter activeFilter,  String? expandedNoticeId,  Set<String> pendingReadIds,  bool isMarkingAllRead,  NoticeActionError? snackbarError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
return $default(_that.notices,_that.activeFilter,_that.expandedNoticeId,_that.pendingReadIds,_that.isMarkingAllRead,_that.snackbarError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NoticeEntity> notices,  NoticeFilter activeFilter,  String? expandedNoticeId,  Set<String> pendingReadIds,  bool isMarkingAllRead,  NoticeActionError? snackbarError)  $default,) {final _that = this;
switch (_that) {
case _NoticeBoardState():
return $default(_that.notices,_that.activeFilter,_that.expandedNoticeId,_that.pendingReadIds,_that.isMarkingAllRead,_that.snackbarError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NoticeEntity> notices,  NoticeFilter activeFilter,  String? expandedNoticeId,  Set<String> pendingReadIds,  bool isMarkingAllRead,  NoticeActionError? snackbarError)?  $default,) {final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
return $default(_that.notices,_that.activeFilter,_that.expandedNoticeId,_that.pendingReadIds,_that.isMarkingAllRead,_that.snackbarError);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeBoardState extends NoticeBoardState {
  const _NoticeBoardState({required this.notices, this.activeFilter = NoticeFilter.all, this.expandedNoticeId, this.pendingReadIds = const <String>{}, this.isMarkingAllRead = false, this.snackbarError}): super._();
  

@override final  List<NoticeEntity> notices;
@override@JsonKey() final  NoticeFilter activeFilter;
@override final  String? expandedNoticeId;
@override@JsonKey() final  Set<String> pendingReadIds;
@override@JsonKey() final  bool isMarkingAllRead;
@override final  NoticeActionError? snackbarError;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeBoardStateCopyWith<_NoticeBoardState> get copyWith => __$NoticeBoardStateCopyWithImpl<_NoticeBoardState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeBoardState&&const DeepCollectionEquality().equals(other.notices, notices)&&(identical(other.activeFilter, activeFilter) || other.activeFilter == activeFilter)&&(identical(other.expandedNoticeId, expandedNoticeId) || other.expandedNoticeId == expandedNoticeId)&&const DeepCollectionEquality().equals(other.pendingReadIds, pendingReadIds)&&(identical(other.isMarkingAllRead, isMarkingAllRead) || other.isMarkingAllRead == isMarkingAllRead)&&(identical(other.snackbarError, snackbarError) || other.snackbarError == snackbarError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(notices),activeFilter,expandedNoticeId,const DeepCollectionEquality().hash(pendingReadIds),isMarkingAllRead,snackbarError);
}

@override
String toString() {
    return 'NoticeBoardState(notices: $notices, activeFilter: $activeFilter, expandedNoticeId: $expandedNoticeId, pendingReadIds: $pendingReadIds, isMarkingAllRead: $isMarkingAllRead, snackbarError: $snackbarError)';
}


}

/// @nodoc
abstract mixin class _$NoticeBoardStateCopyWith<$Res> implements $NoticeBoardStateCopyWith<$Res> {
  factory _$NoticeBoardStateCopyWith(_NoticeBoardState value, $Res Function(_NoticeBoardState) _then) = __$NoticeBoardStateCopyWithImpl;
@override @useResult
$Res call({
 List<NoticeEntity> notices, NoticeFilter activeFilter, String? expandedNoticeId, Set<String> pendingReadIds, bool isMarkingAllRead, NoticeActionError? snackbarError
});


@override $NoticeActionErrorCopyWith<$Res>? get snackbarError;

}
/// @nodoc
class __$NoticeBoardStateCopyWithImpl<$Res>
    implements _$NoticeBoardStateCopyWith<$Res> {
  __$NoticeBoardStateCopyWithImpl(this._self, this._then);

  final _NoticeBoardState _self;
  final $Res Function(_NoticeBoardState) _then;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? activeFilter = null,Object? expandedNoticeId = freezed,Object? pendingReadIds = null,Object? isMarkingAllRead = null,Object? snackbarError = freezed,}) {
  return _then(_NoticeBoardState(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeEntity>,activeFilter: null == activeFilter ? _self.activeFilter : activeFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,pendingReadIds: null == pendingReadIds ? _self.pendingReadIds : pendingReadIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,snackbarError: freezed == snackbarError ? _self.snackbarError : snackbarError // ignore: cast_nullable_to_non_nullable
as NoticeActionError?,
  ));
}

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticeActionErrorCopyWith<$Res>? get snackbarError {
    if (_self.snackbarError == null) {
    return null;
  }

  return $NoticeActionErrorCopyWith<$Res>(_self.snackbarError!, (value) {
    return _then(_self.copyWith(snackbarError: value));
  });
}
}

// dart format on
