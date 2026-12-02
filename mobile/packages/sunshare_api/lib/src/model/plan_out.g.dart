// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlanOut extends PlanOut {
  @override
  final SubscriptionPlan plan;
  @override
  final String amountEur;

  factory _$PlanOut([void Function(PlanOutBuilder)? updates]) =>
      (PlanOutBuilder()..update(updates))._build();

  _$PlanOut._({required this.plan, required this.amountEur}) : super._();
  @override
  PlanOut rebuild(void Function(PlanOutBuilder) updates) => (toBuilder()..update(updates)).build();

  @override
  PlanOutBuilder toBuilder() => PlanOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlanOut && plan == other.plan && amountEur == other.amountEur;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, plan.hashCode);
    _$hash = $jc(_$hash, amountEur.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlanOut')
          ..add('plan', plan)
          ..add('amountEur', amountEur))
        .toString();
  }
}

class PlanOutBuilder implements Builder<PlanOut, PlanOutBuilder> {
  _$PlanOut? _$v;

  SubscriptionPlan? _plan;
  SubscriptionPlan? get plan => _$this._plan;
  set plan(SubscriptionPlan? plan) => _$this._plan = plan;

  String? _amountEur;
  String? get amountEur => _$this._amountEur;
  set amountEur(String? amountEur) => _$this._amountEur = amountEur;

  PlanOutBuilder() {
    PlanOut._defaults(this);
  }

  PlanOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _plan = $v.plan;
      _amountEur = $v.amountEur;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlanOut other) {
    _$v = other as _$PlanOut;
  }

  @override
  void update(void Function(PlanOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlanOut build() => _build();

  _$PlanOut _build() {
    final _$result = _$v ??
        _$PlanOut._(
          plan: BuiltValueNullFieldError.checkNotNull(plan, r'PlanOut', 'plan'),
          amountEur: BuiltValueNullFieldError.checkNotNull(amountEur, r'PlanOut', 'amountEur'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
