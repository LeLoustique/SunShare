// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_plan.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubscriptionPlan _$monthly = const SubscriptionPlan._('monthly');
const SubscriptionPlan _$yearly = const SubscriptionPlan._('yearly');

SubscriptionPlan _$valueOf(String name) {
  switch (name) {
    case 'monthly':
      return _$monthly;
    case 'yearly':
      return _$yearly;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubscriptionPlan> _$values = BuiltSet<SubscriptionPlan>(const <SubscriptionPlan>[
  _$monthly,
  _$yearly,
]);

class _$SubscriptionPlanMeta {
  const _$SubscriptionPlanMeta();
  SubscriptionPlan get monthly => _$monthly;
  SubscriptionPlan get yearly => _$yearly;
  SubscriptionPlan valueOf(String name) => _$valueOf(name);
  BuiltSet<SubscriptionPlan> get values => _$values;
}

abstract class _$SubscriptionPlanMixin {
  // ignore: non_constant_identifier_names
  _$SubscriptionPlanMeta get SubscriptionPlan => const _$SubscriptionPlanMeta();
}

Serializer<SubscriptionPlan> _$subscriptionPlanSerializer = _$SubscriptionPlanSerializer();

class _$SubscriptionPlanSerializer implements PrimitiveSerializer<SubscriptionPlan> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'monthly': 'monthly',
    'yearly': 'yearly',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'monthly': 'monthly',
    'yearly': 'yearly',
  };

  @override
  final Iterable<Type> types = const <Type>[SubscriptionPlan];
  @override
  final String wireName = 'SubscriptionPlan';

  @override
  Object serialize(Serializers serializers, SubscriptionPlan object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SubscriptionPlan deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SubscriptionPlan.valueOf(_fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
