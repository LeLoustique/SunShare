import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunshare/features/subscription/subscription_card.dart';
import 'package:sunshare/router.dart';
import 'package:sunshare_api/sunshare_api.dart';

import 'helpers.dart';

Future<FakeSubscriptionRepository> openProfile(
  WidgetTester tester,
  SubscriptionOut subscription, {
  bool purchasesAllowed = true,
}) async {
  final repository = FakeSubscriptionRepository(subscription);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(loggedIn: true, role: UserRole.mixed),
    subscription: repository,
    purchasesAllowed: purchasesAllowed,
  );
  await goToProfile(tester);
  return repository;
}

/// Comme au retour d'une page Stripe : l'app s'ouvre sur cette adresse.
Future<void> goTo(WidgetTester tester, String location) async {
  final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
}

void main() {
  group('profil', () {
    testWidgets('sans abonnement : formules et mois offert, souscription', (tester) async {
      final repository = await openProfile(tester, noSubscription);

      expect(find.text('Premier mois offert'), findsOneWidget);
      expect(find.text('5,00 € par mois'), findsOneWidget);
      await tester.tap(find.text('50,00 € par an'));
      await tester.pumpAndSettle();

      expect(repository.checkouts, [SubscriptionPlan.yearly]);
      expect(repository.opened, ['https://checkout.stripe.test/yearly']);
    });

    testWidgets('abonné : formule, échéance, portail client', (tester) async {
      final repository = await openProfile(tester, subscriptionOut());

      expect(find.text('Formule mensuelle'), findsOneWidget);
      expect(find.text('Prochaine échéance le 02/01/2027'), findsOneWidget);
      expect(find.text('Premier mois offert'), findsNothing);
      await tester.tap(find.text('Gérer mon abonnement'));
      await tester.pumpAndSettle();

      expect(repository.opened, ['https://billing.stripe.test/portail']);
    });

    testWidgets('mois offert en cours', (tester) async {
      await openProfile(
        tester,
        subscriptionOut(status: SubscriptionStatus.trialing, trialEnd: DateTime.utc(2027, 1, 15, 9)),
      );
      expect(find.text('Mois offert jusqu’au 15/01/2027'), findsOneWidget);
    });

    testWidgets('résiliation programmée', (tester) async {
      await openProfile(tester, subscriptionOut(cancelAtPeriodEnd: true));
      expect(find.text('Résilié : accès jusqu’au 02/01/2027'), findsOneWidget);
      expect(find.textContaining('Prochaine échéance'), findsNothing);
    });

    testWidgets('abonnement terminé : pas de second mois offert', (tester) async {
      await openProfile(tester, subscriptionOut(status: SubscriptionStatus.canceled));
      expect(find.text('Votre abonnement a pris fin.'), findsOneWidget);
      expect(find.text('Premier mois offert'), findsNothing);
      expect(find.text('5,00 € par mois'), findsOneWidget);
    });

    testWidgets('application mobile : pas d’achat dans l’app', (tester) async {
      await openProfile(tester, noSubscription, purchasesAllowed: false);

      expect(find.text('Abonnez-vous depuis l’application web SunShare.'), findsOneWidget);
      expect(find.text('5,00 € par mois'), findsNothing);
    });

    testWidgets('retour de Stripe avant le webhook, puis actualisation', (tester) async {
      final repository = await openProfile(tester, noSubscription);

      await goTo(tester, '/profil?abonnement=ok');
      expect(find.textContaining('s’active dans quelques instants'), findsOneWidget);

      repository.subscription = subscriptionOut(status: SubscriptionStatus.trialing);
      await tester.tap(find.byTooltip('Actualiser'));
      await tester.pumpAndSettle();
      expect(find.text('Bienvenue ! Votre abonnement est actif.'), findsOneWidget);
    });

    testWidgets('paiement annulé chez Stripe', (tester) async {
      await openProfile(tester, noSubscription);
      await goTo(tester, '/profil?abonnement=annule');
      expect(find.text('Paiement annulé : rien n’a été souscrit.'), findsOneWidget);
    });
  });

  testWidgets('tableau de bord réservé aux abonnés', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(loggedIn: true, role: UserRole.mixed),
      subscription: FakeSubscriptionRepository(noSubscription),
    );

    expect(find.text('Réservé aux abonnés'), findsOneWidget);
    await tester.tap(find.text('Voir l’abonnement'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Mon profil'), findsOneWidget);
    expect(find.text('5,00 € par mois'), findsOneWidget);
  });

  testWidgets('boucles visibles sans abonnement, adhésion désactivée', (tester) async {
    final home = meter(prm: '11111111111111');
    final metersRepository = FakeMetersRepository([home]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(loggedIn: true, role: UserRole.mixed),
      meters: metersRepository,
      loops: FakeLoopsRepository(metersRepository, available: [availableLoop(joinable: [home.id])]),
      subscription: FakeSubscriptionRepository(noSubscription),
    );
    await goToLoop(tester);

    expect(find.text('Saint-Leu'), findsOneWidget);
    expect(find.byType(SubscriptionRequired), findsOneWidget);
    final join = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Demander à rejoindre'));
    expect(join.onPressed, isNull);
  });

  test('prix d’une formule', () {
    final yearly = PlanOut((b) => b
      ..plan = SubscriptionPlan.yearly
      ..amountEur = '50.00');
    expect(formatPlan(yearly), '50,00 € par an');
  });
}
