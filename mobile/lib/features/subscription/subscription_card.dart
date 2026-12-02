import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunshare_api/sunshare_api.dart';

import '../../core/api_errors.dart';
import '../../core/format.dart';
import 'subscription_repository.dart';

const _planNames = {SubscriptionPlan.monthly: 'mensuelle', SubscriptionPlan.yearly: 'annuelle'};
const _perPeriod = {SubscriptionPlan.monthly: 'par mois', SubscriptionPlan.yearly: 'par an'};

/// « 5,00 € par mois », au prix reçu de l'API.
String formatPlan(PlanOut plan) => '${formatEuros(plan.amountEur)} ${_perPeriod[plan.plan]}';

/// Carte « Abonnement » du profil : état, souscription (web) ou accès au portail client Stripe.
/// `returnStatus` : « ok » ou « annule » au retour de la page de paiement Stripe.
class SubscriptionCard extends ConsumerStatefulWidget {
  const SubscriptionCard({super.key, this.returnStatus});

  final String? returnStatus;

  @override
  ConsumerState<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends ConsumerState<SubscriptionCard> {
  bool _opening = false;

  /// Demande l'URL de la page Stripe à l'API, puis l'ouvre à la place de l'app.
  Future<void> _open(Future<String> Function(SubscriptionRepository) urlOf) async {
    setState(() => _opening = true);
    try {
      final url = await urlOf(ref.read(subscriptionRepositoryProvider));
      await ref.read(urlOpenerProvider)(url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (ref.watch(mySubscriptionProvider)) {
          AsyncData(value: final subscription) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      subscription.hasAccess ? Icons.verified_outlined : Icons.workspace_premium_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Text('Abonnement SunShare', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                ..._returnBanner(subscription),
                ...subscription.hasAccess ? _subscribed(subscription) : _offer(subscription),
              ],
            ),
          AsyncError(:final error) => ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(errorMessage(error)),
              trailing: IconButton(
                tooltip: 'Réessayer',
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(mySubscriptionProvider),
              ),
            ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  List<Widget> _returnBanner(SubscriptionOut subscription) {
    final String text;
    if (widget.returnStatus == 'annule') {
      text = 'Paiement annulé : rien n’a été souscrit.';
    } else if (widget.returnStatus != 'ok') {
      return const [];
    } else if (subscription.hasAccess) {
      text = 'Bienvenue ! Votre abonnement est actif.';
    } else {
      // Stripe confirme le paiement par webhook, parfois quelques secondes après le retour
      return [
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: ListTile(
            title: const Text('Paiement enregistré : votre abonnement s’active dans quelques instants.'),
            trailing: IconButton(
              tooltip: 'Actualiser',
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(mySubscriptionProvider),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ];
    }
    return [
      Card(
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: ListTile(title: Text(text)),
      ),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _subscribed(SubscriptionOut s) {
    final plan = s.plan == null ? '' : 'Formule ${_planNames[s.plan]}';
    final periodEnd = s.currentPeriodEnd == null ? null : formatDateTime(s.currentPeriodEnd!);
    final trialEnd = s.trialEnd == null ? null : formatDateTime(s.trialEnd!);
    final lines = [
      if (plan.isNotEmpty) plan,
      if (s.status == SubscriptionStatus.trialing && trialEnd != null) 'Mois offert jusqu’au $trialEnd',
      if (s.cancelAtPeriodEnd && periodEnd != null)
        'Résilié : accès jusqu’au $periodEnd'
      else if (s.status == SubscriptionStatus.pastDue)
        'Paiement en attente : mettez à jour votre moyen de paiement'
      else if (s.status == SubscriptionStatus.active && periodEnd != null)
        'Prochaine échéance le $periodEnd',
    ];
    return [
      for (final line in lines) Text(line),
      const SizedBox(height: 12),
      if (ref.watch(purchasesAllowedProvider))
        OutlinedButton.icon(
          onPressed: _opening ? null : () => _open((repository) => repository.portalUrl()),
          icon: const Icon(Icons.manage_accounts_outlined),
          label: const Text('Gérer mon abonnement'),
        )
      else
        const Text('Gérez votre abonnement depuis l’application web SunShare.'),
    ];
  }

  List<Widget> _offer(SubscriptionOut s) {
    final theme = Theme.of(context);
    return [
      if (s.status == SubscriptionStatus.canceled) const Text('Votre abonnement a pris fin.'),
      const Text(
        'L’abonnement permet de rejoindre une boucle de quartier et de suivre votre tableau de '
        'bord. Le même pour les producteurs et les consommateurs.',
      ),
      if (s.trialAvailable) ...[
        const SizedBox(height: 8),
        Text('Premier mois offert', style: theme.textTheme.titleSmall),
      ],
      const SizedBox(height: 12),
      if (!ref.watch(purchasesAllowedProvider))
        const Text('Abonnez-vous depuis l’application web SunShare.')
      else
        switch (ref.watch(subscriptionPlansProvider)) {
          AsyncData(value: final plans) => Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final plan in plans)
                  FilledButton(
                    onPressed: _opening
                        ? null
                        : () => _open((repository) => repository.checkoutUrl(plan.plan)),
                    child: Text(formatPlan(plan)),
                  ),
              ],
            ),
          AsyncError(:final error) => Text(errorMessage(error)),
          _ => const Center(child: CircularProgressIndicator()),
        },
    ];
  }
}

/// À la place d'une fonction réservée aux abonnés : explique et renvoie vers le profil.
class SubscriptionRequired extends StatelessWidget {
  const SubscriptionRequired({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: const Text('Réservé aux abonnés'),
              subtitle: Text(text),
            ),
            FilledButton(
              onPressed: () => context.go('/profil'),
              child: const Text('Voir l’abonnement'),
            ),
          ],
        ),
      ),
    );
  }
}
