//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sunshare_api/src/model/subscription_plan.dart';
import 'package:sunshare_api/src/model/subscription_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'subscription_out.g.dart';

/// SubscriptionOut
///
/// Properties:
/// * [status]
/// * [plan]
/// * [trialEnd]
/// * [currentPeriodEnd]
/// * [cancelAtPeriodEnd]
/// * [hasAccess]
/// * [trialAvailable]
@BuiltValue()
abstract class SubscriptionOut implements Built<SubscriptionOut, SubscriptionOutBuilder> {
  @BuiltValueField(wireName: r'status')
  SubscriptionStatus get status;
  // enum statusEnum {  none,  incomplete,  incomplete_expired,  trialing,  active,  past_due,  unpaid,  paused,  canceled,  };

  @BuiltValueField(wireName: r'plan')
  SubscriptionPlan? get plan;
  // enum planEnum {  monthly,  yearly,  };

  @BuiltValueField(wireName: r'trial_end')
  DateTime? get trialEnd;

  @BuiltValueField(wireName: r'current_period_end')
  DateTime? get currentPeriodEnd;

  @BuiltValueField(wireName: r'cancel_at_period_end')
  bool get cancelAtPeriodEnd;

  @BuiltValueField(wireName: r'has_access')
  bool get hasAccess;

  @BuiltValueField(wireName: r'trial_available')
  bool get trialAvailable;

  SubscriptionOut._();

  factory SubscriptionOut([void updates(SubscriptionOutBuilder b)]) = _$SubscriptionOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubscriptionOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubscriptionOut> get serializer => _$SubscriptionOutSerializer();
}

class _$SubscriptionOutSerializer implements PrimitiveSerializer<SubscriptionOut> {
  @override
  final Iterable<Type> types = const [SubscriptionOut, _$SubscriptionOut];

  @override
  final String wireName = r'SubscriptionOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubscriptionOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SubscriptionStatus),
    );
    yield r'plan';
    yield object.plan == null
        ? null
        : serializers.serialize(
            object.plan,
            specifiedType: const FullType.nullable(SubscriptionPlan),
          );
    yield r'trial_end';
    yield object.trialEnd == null
        ? null
        : serializers.serialize(
            object.trialEnd,
            specifiedType: const FullType.nullable(DateTime),
          );
    yield r'current_period_end';
    yield object.currentPeriodEnd == null
        ? null
        : serializers.serialize(
            object.currentPeriodEnd,
            specifiedType: const FullType.nullable(DateTime),
          );
    yield r'cancel_at_period_end';
    yield serializers.serialize(
      object.cancelAtPeriodEnd,
      specifiedType: const FullType(bool),
    );
    yield r'has_access';
    yield serializers.serialize(
      object.hasAccess,
      specifiedType: const FullType(bool),
    );
    yield r'trial_available';
    yield serializers.serialize(
      object.trialAvailable,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SubscriptionOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubscriptionOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SubscriptionStatus),
          ) as SubscriptionStatus;
          result.status = valueDes;
          break;
        case r'plan':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SubscriptionPlan),
          ) as SubscriptionPlan?;
          if (valueDes == null) continue;
          result.plan = valueDes;
          break;
        case r'trial_end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.trialEnd = valueDes;
          break;
        case r'current_period_end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.currentPeriodEnd = valueDes;
          break;
        case r'cancel_at_period_end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.cancelAtPeriodEnd = valueDes;
          break;
        case r'has_access':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasAccess = valueDes;
          break;
        case r'trial_available':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.trialAvailable = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SubscriptionOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubscriptionOutBuilder();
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
