// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_statement_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminStatementOut extends AdminStatementOut {
  @override
  final String id;
  @override
  final String? number;
  @override
  final String loopId;
  @override
  final String loopName;
  @override
  final String period;
  @override
  final MeterDirection direction;
  @override
  final StatementStatus status;
  @override
  final num kwh;
  @override
  final String priceEurKwh;
  @override
  final String networkFeeEurKwh;
  @override
  final String energyEur;
  @override
  final String networkFeeEur;
  @override
  final String totalEur;
  @override
  final DateTime? issuedAt;
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final String email;

  factory _$AdminStatementOut([void Function(AdminStatementOutBuilder)? updates]) =>
      (AdminStatementOutBuilder()..update(updates))._build();

  _$AdminStatementOut._(
      {required this.id,
      this.number,
      required this.loopId,
      required this.loopName,
      required this.period,
      required this.direction,
      required this.status,
      required this.kwh,
      required this.priceEurKwh,
      required this.networkFeeEurKwh,
      required this.energyEur,
      required this.networkFeeEur,
      required this.totalEur,
      this.issuedAt,
      required this.firstName,
      required this.lastName,
      required this.email})
      : super._();
  @override
  AdminStatementOut rebuild(void Function(AdminStatementOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminStatementOutBuilder toBuilder() => AdminStatementOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminStatementOut &&
        id == other.id &&
        number == other.number &&
        loopId == other.loopId &&
        loopName == other.loopName &&
        period == other.period &&
        direction == other.direction &&
        status == other.status &&
        kwh == other.kwh &&
        priceEurKwh == other.priceEurKwh &&
        networkFeeEurKwh == other.networkFeeEurKwh &&
        energyEur == other.energyEur &&
        networkFeeEur == other.networkFeeEur &&
        totalEur == other.totalEur &&
        issuedAt == other.issuedAt &&
        firstName == other.firstName &&
        lastName == other.lastName &&
        email == other.email;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, loopId.hashCode);
    _$hash = $jc(_$hash, loopName.hashCode);
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, direction.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, kwh.hashCode);
    _$hash = $jc(_$hash, priceEurKwh.hashCode);
    _$hash = $jc(_$hash, networkFeeEurKwh.hashCode);
    _$hash = $jc(_$hash, energyEur.hashCode);
    _$hash = $jc(_$hash, networkFeeEur.hashCode);
    _$hash = $jc(_$hash, totalEur.hashCode);
    _$hash = $jc(_$hash, issuedAt.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminStatementOut')
          ..add('id', id)
          ..add('number', number)
          ..add('loopId', loopId)
          ..add('loopName', loopName)
          ..add('period', period)
          ..add('direction', direction)
          ..add('status', status)
          ..add('kwh', kwh)
          ..add('priceEurKwh', priceEurKwh)
          ..add('networkFeeEurKwh', networkFeeEurKwh)
          ..add('energyEur', energyEur)
          ..add('networkFeeEur', networkFeeEur)
          ..add('totalEur', totalEur)
          ..add('issuedAt', issuedAt)
          ..add('firstName', firstName)
          ..add('lastName', lastName)
          ..add('email', email))
        .toString();
  }
}

class AdminStatementOutBuilder implements Builder<AdminStatementOut, AdminStatementOutBuilder> {
  _$AdminStatementOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _number;
  String? get number => _$this._number;
  set number(String? number) => _$this._number = number;

  String? _loopId;
  String? get loopId => _$this._loopId;
  set loopId(String? loopId) => _$this._loopId = loopId;

  String? _loopName;
  String? get loopName => _$this._loopName;
  set loopName(String? loopName) => _$this._loopName = loopName;

  String? _period;
  String? get period => _$this._period;
  set period(String? period) => _$this._period = period;

  MeterDirection? _direction;
  MeterDirection? get direction => _$this._direction;
  set direction(MeterDirection? direction) => _$this._direction = direction;

  StatementStatus? _status;
  StatementStatus? get status => _$this._status;
  set status(StatementStatus? status) => _$this._status = status;

  num? _kwh;
  num? get kwh => _$this._kwh;
  set kwh(num? kwh) => _$this._kwh = kwh;

  String? _priceEurKwh;
  String? get priceEurKwh => _$this._priceEurKwh;
  set priceEurKwh(String? priceEurKwh) => _$this._priceEurKwh = priceEurKwh;

  String? _networkFeeEurKwh;
  String? get networkFeeEurKwh => _$this._networkFeeEurKwh;
  set networkFeeEurKwh(String? networkFeeEurKwh) => _$this._networkFeeEurKwh = networkFeeEurKwh;

  String? _energyEur;
  String? get energyEur => _$this._energyEur;
  set energyEur(String? energyEur) => _$this._energyEur = energyEur;

  String? _networkFeeEur;
  String? get networkFeeEur => _$this._networkFeeEur;
  set networkFeeEur(String? networkFeeEur) => _$this._networkFeeEur = networkFeeEur;

  String? _totalEur;
  String? get totalEur => _$this._totalEur;
  set totalEur(String? totalEur) => _$this._totalEur = totalEur;

  DateTime? _issuedAt;
  DateTime? get issuedAt => _$this._issuedAt;
  set issuedAt(DateTime? issuedAt) => _$this._issuedAt = issuedAt;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  AdminStatementOutBuilder() {
    AdminStatementOut._defaults(this);
  }

  AdminStatementOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _number = $v.number;
      _loopId = $v.loopId;
      _loopName = $v.loopName;
      _period = $v.period;
      _direction = $v.direction;
      _status = $v.status;
      _kwh = $v.kwh;
      _priceEurKwh = $v.priceEurKwh;
      _networkFeeEurKwh = $v.networkFeeEurKwh;
      _energyEur = $v.energyEur;
      _networkFeeEur = $v.networkFeeEur;
      _totalEur = $v.totalEur;
      _issuedAt = $v.issuedAt;
      _firstName = $v.firstName;
      _lastName = $v.lastName;
      _email = $v.email;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminStatementOut other) {
    _$v = other as _$AdminStatementOut;
  }

  @override
  void update(void Function(AdminStatementOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminStatementOut build() => _build();

  _$AdminStatementOut _build() {
    final _$result = _$v ??
        _$AdminStatementOut._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'AdminStatementOut', 'id'),
          number: number,
          loopId: BuiltValueNullFieldError.checkNotNull(loopId, r'AdminStatementOut', 'loopId'),
          loopName:
              BuiltValueNullFieldError.checkNotNull(loopName, r'AdminStatementOut', 'loopName'),
          period: BuiltValueNullFieldError.checkNotNull(period, r'AdminStatementOut', 'period'),
          direction:
              BuiltValueNullFieldError.checkNotNull(direction, r'AdminStatementOut', 'direction'),
          status: BuiltValueNullFieldError.checkNotNull(status, r'AdminStatementOut', 'status'),
          kwh: BuiltValueNullFieldError.checkNotNull(kwh, r'AdminStatementOut', 'kwh'),
          priceEurKwh: BuiltValueNullFieldError.checkNotNull(
              priceEurKwh, r'AdminStatementOut', 'priceEurKwh'),
          networkFeeEurKwh: BuiltValueNullFieldError.checkNotNull(
              networkFeeEurKwh, r'AdminStatementOut', 'networkFeeEurKwh'),
          energyEur:
              BuiltValueNullFieldError.checkNotNull(energyEur, r'AdminStatementOut', 'energyEur'),
          networkFeeEur: BuiltValueNullFieldError.checkNotNull(
              networkFeeEur, r'AdminStatementOut', 'networkFeeEur'),
          totalEur:
              BuiltValueNullFieldError.checkNotNull(totalEur, r'AdminStatementOut', 'totalEur'),
          issuedAt: issuedAt,
          firstName:
              BuiltValueNullFieldError.checkNotNull(firstName, r'AdminStatementOut', 'firstName'),
          lastName:
              BuiltValueNullFieldError.checkNotNull(lastName, r'AdminStatementOut', 'lastName'),
          email: BuiltValueNullFieldError.checkNotNull(email, r'AdminStatementOut', 'email'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
