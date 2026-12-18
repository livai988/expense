import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/profile_providers.dart';
import '../widgets/profile_view_data.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({
    super.key,
    required this.uid,
    required this.onSignOut,
    required this.onLanguageChanged,
  });

  final String uid;
  final Future<void> Function() onSignOut;
  final ValueChanged<String> onLanguageChanged;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  String _language = 'Français';

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Vous devrez vous reconnecter pour revenir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      await widget.onSignOut();
    }
  }

  Future<void> _chooseLanguage() async {
    final language = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choisir la langue',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            RadioGroup<String>(
              groupValue: _language,
              onChanged: (value) => Navigator.pop(context, value),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in const ['Français', 'English', 'العربية'])
                    RadioListTile<String>(value: option, title: Text(option)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (language != null) {
      setState(() => _language = language);
      widget.onLanguageChanged(language);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileStreamProvider(widget.uid));

    return profileState.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Profil introuvable.')),
          );
        }
        return _buildProfile(
          ProfileViewData(
            displayName:
                user.displayName ??
                user.email ??
                (user.isAnonymous ? 'Compte invité' : 'Utilisateur'),
            email: user.email,
            photoUrl: user.photoUrl,
            isAnonymous: user.isAnonymous,
            memberSince: user.createdAt,
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Impossible de charger le profil.\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfile(ProfileViewData profile) {
    final theme = Theme.of(context);
    final memberSince = profile.memberSince;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundImage: profile.photoUrl == null
                          ? null
                          : NetworkImage(profile.photoUrl!),
                      child: profile.photoUrl == null
                          ? Icon(
                              profile.isAnonymous
                                  ? Icons.person_outline
                                  : Icons.person,
                              size: 44,
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email ??
                          (profile.isAnonymous
                              ? 'Compte invité'
                              : 'Adresse e-mail indisponible'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      avatar: Icon(
                        profile.isAnonymous
                            ? Icons.person_outline
                            : Icons.verified_user_outlined,
                        size: 18,
                      ),
                      label: Text(
                        profile.isAnonymous ? 'Compte invité' : 'Compte actif',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Informations',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Adresse e-mail'),
                    subtitle: Text(profile.email ?? 'Non renseignée'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Membre depuis'),
                    subtitle: Text(
                      memberSince == null
                          ? 'Non renseignée'
                          : MaterialLocalizations.of(context)
                                .formatMediumDate(memberSince),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Paramètres',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: const Text('Langue'),
                    subtitle: Text(_language),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _chooseLanguage,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    enabled: !profile.isAnonymous,
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Modifier le mot de passe'),
                    subtitle: Text(
                      profile.isAnonymous
                          ? 'Indisponible pour un compte invité'
                          : 'Changer votre mot de passe',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: profile.isAnonymous
                        ? null
                        : () => context.pushNamed('updatePassword'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _confirmSignOut,
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
