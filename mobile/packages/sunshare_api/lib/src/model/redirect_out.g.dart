// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redirect_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RedirectOut extends RedirectOut {
  @override
  final String url;

  factory _$RedirectOut([void Function(RedirectOutBuilder)? updates]) =>
      (RedirectOutBuilder()..update(updates))._build();

  _$RedirectOut._({required this.url}) : super._();
  @override
  RedirectOut rebuild(void Function(RedirectOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RedirectOutBuilder toBuilder() => RedirectOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RedirectOut && url == other.url;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RedirectOut')..add('url', url)).toString();
  }
}

class RedirectOutBuilder implements Builder<RedirectOut, RedirectOutBuilder> {
  _$RedirectOut? _$v;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  RedirectOutBuilder() {
    RedirectOut._defaults(this);
  }

  RedirectOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _url = $v.url;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RedirectOut other) {
    _$v = other as _$RedirectOut;
  }

  @override
  void update(void Function(RedirectOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RedirectOut build() => _build();

  _$RedirectOut _build() {
    final _$result = _$v ??
        _$RedirectOut._(
          url: BuiltValueNullFieldError.checkNotNull(url, r'RedirectOut', 'url'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
