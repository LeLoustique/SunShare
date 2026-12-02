import 'package:test/test.dart';
import 'package:sunshare_api/sunshare_api.dart';


/// tests for AbonnementApi
void main() {
  final instance = SunshareApi().getAbonnementApi();

  group(AbonnementApi, () {
    // List Subscription Plans
    //
    // Formules proposées (mensuelle, annuelle), aux prix TTC fixés dans Stripe.
    //
    //Future<BuiltList<PlanOut>> listSubscriptionPlans() async
    test('test listSubscriptionPlans', () async {
      // TODO
    });

    // Open Subscription Portal
    //
    // Portail client Stripe : moyen de paiement, factures, changement de formule, résiliation.
    //
    //Future<RedirectOut> openSubscriptionPortal() async
    test('test openSubscriptionPortal', () async {
      // TODO
    });

    // Read My Subscription
    //
    //Future<SubscriptionOut> readMySubscription() async
    test('test readMySubscription', () async {
      // TODO
    });

    // Start Subscription Checkout
    //
    // Page de paiement Stripe pour souscrire ; le premier mois est offert s'il n'a jamais servi.
    //
    //Future<RedirectOut> startSubscriptionCheckout(CheckoutRequest checkoutRequest) async
    test('test startSubscriptionCheckout', () async {
      // TODO
    });

  });
}
