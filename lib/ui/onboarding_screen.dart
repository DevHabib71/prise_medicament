import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'common.dart';
import 'profile_form.dart';

/// Premier lancement : présentation, avertissement médical, premier profil.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(Icons.medication, size: 88, color: theme.colorScheme.primary),
            Text(
              l.welcomeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            if (!_accepted) ...[
              Text(l.welcomeText, style: theme.textTheme.titleMedium),
              const SizedBox(height: 24),
              Card(
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        l.disclaimerTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(l.disclaimer, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => setState(() => _accepted = true),
                child: Text(l.accept),
              ),
            ] else ...[
              Text(l.firstProfile, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              ProfileForm(
                submitLabel: l.start,
                onSubmit: (p) async {
                  final state = context.read<AppState>();
                  state.settings.profileId = await state.repo.saveProfile(p);
                  state.settings.accepted = true;
                  await state.reload();
                  await state.askPermissions();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
