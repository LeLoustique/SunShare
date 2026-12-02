// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SubscriptionOut extends SubscriptionOut {
  @override
  final SubscriptionStatus status;
  @override
  final SubscriptionPlan? plan;
  @override
  final DateTime? trialEnd;
  @override
  final DateTime? currentPeriodEnd;
  @override
  final bool cancelAtPeriodEnd;
  @override
  final bool hasAccess;
  @override
  final bool trialAvailable;

  factory _$SubscriptionOut([void Function(SubscriptionOutBuilder)? updates]) =>
      (SubscriptionOutBuilder()..update(updates))._build();

  _$SubscriptionOut._(
      {required this.status,
      this.plan,
      this.trialEnd,
      this.currentPeriodEnd,
      required this.cancelAtPeriodEnd,
      required this.hasAccess,
      required this.trialAvailable})
      : super._();
  @override
  SubscriptionOut rebuild(void Function(SubscriptionOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubscriptionOutBuilder toBuilder() => SubscriptionOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubscriptionOut &&
        status == other.status &&
        plan == other.plan &&
        trialEnd == other.trialEnd &&
        currentPeriodEnd == other.currentPeriodEnd &&
        cancelAtPeriodEnd == other.cancelAtPeriodEnd &&
        hasAccess == other.hasAccess &&
        trialAvailable == other.trialAvailable;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, plan.hashCode);
    _$hash = $jc(_$hash, trialEnd.hashCode);
    _$hash = $jc(_$hash, currentPeriodEnd.hashCode);
    _$hash = $jc(_$hash, cancelAtPeriodEnd.hashCode);
    _$hash = $jc(_$hash, hasAccess.hashCode);
    _$hash = $jc(_$hash, trialAvailable.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubscriptionOut')
          ..add('status', status)
          ..add('plan', plan)
          ..add('trialEnd', trialEnd)
          ..add('currentPeriodEnd', currentPeriodEnd)
          ..add('cancelAtPeriodEnd', cancelAtPeriodEnd)
          ..add('hasAccess', hasAccess)
          ..add('trialAvailable', trialAvailable))
        .toString();
  }
}

class SubscriptionOutBuilder implements Builder<SubscriptionOut, SubscriptionOutBuilder> {
  _$SubscriptionOut? _$v;

  SubscriptionStatus? _status;
  SubscriptionStatus? get status => _$this._status;
  set status(SubscriptionStatus? status) => _$this._status = status;

  SubscriptionPlan? _plan;
  SubscriptionPlan? get plan => _$this._plan;
  set plan(SubscriptionPlan? plan) => _$this._plan = plan;

  DateTime? _trialEnd;
  DateTime? get trialEnd => _$this._trialEnd;
  set trialEnd(DateTime? trialEnd) => _$this._trialEnd = trialEnd;

  DateTime? _currentPeriodEnd;
  DateTime? get currentPeriodEnd => _$this._currentPeriodEnd;
  set currentPeriodEnd(DateTime? currentPeriodEnd) => _$this._currentPeriodEnd = currentPeriodEnd;

  bool? _cancelAtPeriodEnd;
  bool? get cancelAtPeriodEnd => _$this._cancelAtPeriodEnd;
  set cancelAtPeriodEnd(bool? cancelAtPeriodEnd) => _$this._cancelAtPeriodEnd = cancelAtPeriodEnd;

  bool? _hasAccess;
  bool? get hasAccess => _$this._hasAccess;
  set hasAccess(bool? hasAccess) => _$this._hasAccess = hasAccess;

  bool? _trialAvailable;
  bool? get trialAvailable => _$this._trialAvailable;
  set trialAvailable(bool? trialAvailable) => _$this._trialAvailable = trialAvailable;

  SubscriptionOutBuilder() {
    SubscriptionOut._defaults(this);
  }

  SubscriptionOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _plan = $v.plan;
      _trialEnd = $v.trialEnd;
      _currentPeriodEnd = $v.currentPeriodEnd;
      _cancelAtPeriodEnd = $v.cancelAtPeriodEnd;
      _hasAccess = $v.hasAccess;
      _trialAvailable = $v.trialAvailable;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubscriptionOut other) {
    _$v = other as _$SubscriptionOut;
  }

  @override
  void update(void Function(SubscriptionOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubscriptionOut build() => _build();

  _$SubscriptionOut _build() {
    final _$result = _$v ??
        _$SubscriptionOut._(
          status: BuiltValueNullFieldError.checkNotNull(status, r'SubscriptionOut', 'status'),
          plan: plan,
          trialEnd: trialEnd,
          currentPeriodEnd: currentPeriodEnd,
          cancelAtPeriodEnd: BuiltValueNullFieldError.checkNotNull(
              cancelAtPeriodEnd, r'SubscriptionOut', 'cancelAtPeriodEnd'),
          hasAccess:
              BuiltValueNullFieldError.checkNotNull(hasAccess, r'SubscriptionOut', 'hasAccess'),
          trialAvailable: BuiltValueNullFieldError.checkNotNull(
              trialAvailable, r'SubscriptionOut', 'trialAvailable'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
