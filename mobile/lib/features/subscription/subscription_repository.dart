import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunshare_api/sunshare_api.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api.dart';
import '../auth/auth_controller.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._api);

  final SunshareApi _api;

  AbonnementApi get _subscriptions => _api.getAbonnementApi();

  Future<SubscriptionOut> mine() async => (await _subscriptions.readMySubscription()).data!;

  /// Formules aux prix TTC fixés dans Stripe (le code de l'app ne contient aucun montant).
  Future<List<PlanOut>> plans() async =>
      (await _subscriptions.listSubscriptionPlans()).data!.toList();

  /// Page de paiement Stripe (premier mois offert s'il n'a jamais servi).
  Future<String> checkoutUrl(SubscriptionPlan plan) async => (await _subscriptions
          .startSubscriptionCheckout(checkoutRequest: CheckoutRequest((b) => b..plan = plan)))
      .data!
      .url;

  /// Portail client Stripe : moyen de paiement, factures, changement de formule, résiliation.
  Future<String> portalUrl() async => (await _subscriptions.openSubscriptionPortal()).data!.url;
}

final subscriptionRepositoryProvider =
    Provider<SubscriptionRepository>((ref) => SubscriptionRepository(ref.watch(apiProvider)));

/// Rechargé quand l'utilisateur change.
final mySubscriptionProvider = FutureProvider<SubscriptionOut>((ref) {
  ref.watch(authControllerProvider.select((auth) => auth.value?.id));
  return ref.watch(subscriptionRepositoryProvider).mine();
});

final subscriptionPlansProvider = FutureProvider<List<PlanOut>>(
  (ref) => ref.watch(subscriptionRepositoryProvider).plans(),
);

/// La souscription se fait sur le web : les stores imposeraient leurs achats intégrés pour un
/// abonnement vendu dans l'app mobile. Remplacé dans les tests.
final purchasesAllowedProvider = Provider<bool>((ref) => kIsWeb);

/// Ouvre une page Stripe dans l'onglet courant (Stripe y renvoie l'utilisateur ensuite).
/// Remplacé dans les tests.
typedef UrlOpener = Future<void> Function(String url);

final urlOpenerProvider = Provider<UrlOpener>(
  (ref) => (url) async {
    await launchUrl(Uri.parse(url), webOnlyWindowName: '_self');
  },
);
