// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CheckoutRequest extends CheckoutRequest {
  @override
  final SubscriptionPlan plan;

  factory _$CheckoutRequest([void Function(CheckoutRequestBuilder)? updates]) =>
      (CheckoutRequestBuilder()..update(updates))._build();

  _$CheckoutRequest._({required this.plan}) : super._();
  @override
  CheckoutRequest rebuild(void Function(CheckoutRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CheckoutRequestBuilder toBuilder() => CheckoutRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CheckoutRequest && plan == other.plan;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, plan.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CheckoutRequest')..add('plan', plan)).toString();
  }
}

class CheckoutRequestBuilder implements Builder<CheckoutRequest, CheckoutRequestBuilder> {
  _$CheckoutRequest? _$v;

  SubscriptionPlan? _plan;
  SubscriptionPlan? get plan => _$this._plan;
  set plan(SubscriptionPlan? plan) => _$this._plan = plan;

  CheckoutRequestBuilder() {
    CheckoutRequest._defaults(this);
  }

  CheckoutRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _plan = $v.plan;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CheckoutRequest other) {
    _$v = other as _$CheckoutRequest;
  }

  @override
  void update(void Function(CheckoutRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CheckoutRequest build() => _build();

  _$CheckoutRequest _build() {
    final _$result = _$v ??
        _$CheckoutRequest._(
          plan: BuiltValueNullFieldError.checkNotNull(plan, r'CheckoutRequest', 'plan'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
