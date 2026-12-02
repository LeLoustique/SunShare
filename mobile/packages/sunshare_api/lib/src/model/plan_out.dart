//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunshare_api/src/model/subscription_plan.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plan_out.g.dart';

/// Formule d'abonnement, au prix TTC fixé dans Stripe.
///
/// Properties:
/// * [plan]
/// * [amountEur]
@BuiltValue()
abstract class PlanOut implements Built<PlanOut, PlanOutBuilder> {
  @BuiltValueField(wireName: r'plan')
  SubscriptionPlan get plan;
  // enum planEnum {  monthly,  yearly,  };

  @BuiltValueField(wireName: r'amount_eur')
  String get amountEur;

  PlanOut._();

  factory PlanOut([void updates(PlanOutBuilder b)]) = _$PlanOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlanOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlanOut> get serializer => _$PlanOutSerializer();
}

class _$PlanOutSerializer implements PrimitiveSerializer<PlanOut> {
  @override
  final Iterable<Type> types = const [PlanOut, _$PlanOut];

  @override
  final String wireName = r'PlanOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlanOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'plan';
    yield serializers.serialize(
      object.plan,
      specifiedType: const FullType(SubscriptionPlan),
    );
    yield r'amount_eur';
    yield serializers.serialize(
      object.amountEur,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlanOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlanOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'plan':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SubscriptionPlan),
          ) as SubscriptionPlan;
          result.plan = valueDes;
          break;
        case r'amount_eur':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.amountEur = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlanOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlanOutBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}
