import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/indicateur_sante_service.dart';
import '../../models/indicateur_sante.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final IndicateurSanteService _indicateurService = IndicateurSanteService();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Utilisateur non connecté')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<IndicateurSante?>(
        stream: _indicateurService.streamIndicateursJour(
          userId,
          DateTime.now(),
        ),
        builder: (context, snapshot) {
          final indicateurs = snapshot.data;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildWelcomeCard(authProvider),
                const SizedBox(height: 16),
                _buildDateCard(),
                const SizedBox(height: 16),
                Text(
                  'Indicateurs du jour',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.3,
                  children: [
                    _buildIndicatorCard(
                      context,
                      'Sommeil',
                      Icons.bedtime,
                      indicateurs?.heuresSommeil?.toString() ?? '0',
                      'heures',
                      Colors.indigo,
                      () => _showSommeilDialog(context, userId, indicateurs),
                    ),
                    _buildIndicatorCard(
                      context,
                      'Hydratation',
                      Icons.water_drop,
                      indicateurs?.verresEau?.toString() ?? '0',
                      'verres',
                      Colors.blue,
                      () =>
                          _showHydratationDialog(context, userId, indicateurs),
                    ),
                    _buildIndicatorCard(
                      context,
                      'Activité',
                      Icons.directions_run,
                      indicateurs?.minutesActivite?.toString() ?? '0',
                      'minutes',
                      Colors.orange,
                      () => _showActiviteDialog(context, userId, indicateurs),
                    ),
                    _buildIndicatorCard(
                      context,
                      'Humeur',
                      Icons.emoji_emotions,
                      _getHumeurEmoji(indicateurs?.humeur),
                      '',
                      Colors.pink,
                      () => _showHumeurDialog(context, userId, indicateurs),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard(AuthProvider authProvider) {
    final nom = authProvider.userProfile?.prenom ?? 'Étudiant';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              child: Text(
                nom[0].toUpperCase(),
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, $nom!',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Prenez soin de vous aujourd\'hui'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    return Card(
      color: Colors.teal.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Colors.teal.shade700),
            const SizedBox(width: 12),
            Text(
              DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now()),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.teal.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorCard(
    BuildContext context,
    String title,
    IconData icon,
    String value,
    String unit,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getHumeurEmoji(String? humeur) {
    switch (humeur) {
      case 'excellent':
        return '😄';
      case 'bien':
        return '🙂';
      case 'moyen':
        return '😐';
      case 'mauvais':
        return '😔';
      default:
        return '❓';
    }
  }

  Future<void> _showSommeilDialog(
    BuildContext context,
    String userId,
    IndicateurSante? current,
  ) async {
    int heures = current?.heuresSommeil ?? 0;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Heures de sommeil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$heures heures',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: heures.toDouble(),
                min: 0,
                max: 12,
                divisions: 12,
                label: '$heures h',
                onChanged: (value) {
                  setState(() {
                    heures = value.toInt();
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () async {
                await _indicateurService.sauvegarderIndicateurs(
                  userId,
                  (current ?? IndicateurSante(date: DateTime.now())).copyWith(
                    heuresSommeil: heures,
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showHydratationDialog(
    BuildContext context,
    String userId,
    IndicateurSante? current,
  ) async {
    int verres = current?.verresEau ?? 0;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Verres d\'eau'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$verres verres',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: verres.toDouble(),
                min: 0,
                max: 15,
                divisions: 15,
                label: '$verres verres',
                onChanged: (value) {
                  setState(() {
                    verres = value.toInt();
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () async {
                await _indicateurService.sauvegarderIndicateurs(
                  userId,
                  (current ?? IndicateurSante(date: DateTime.now())).copyWith(
                    verresEau: verres,
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showActiviteDialog(
    BuildContext context,
    String userId,
    IndicateurSante? current,
  ) async {
    int minutes = current?.minutesActivite ?? 0;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Minutes d\'activité'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$minutes minutes',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: minutes.toDouble(),
                min: 0,
                max: 120,
                divisions: 24,
                label: '$minutes min',
                onChanged: (value) {
                  setState(() {
                    minutes = value.toInt();
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () async {
                await _indicateurService.sauvegarderIndicateurs(
                  userId,
                  (current ?? IndicateurSante(date: DateTime.now())).copyWith(
                    minutesActivite: minutes,
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showHumeurDialog(
    BuildContext context,
    String userId,
    IndicateurSante? current,
  ) async {
    final options = [
      {'value': 'excellent', 'label': 'Excellent', 'emoji': '😄'},
      {'value': 'bien', 'label': 'Bien', 'emoji': '🙂'},
      {'value': 'moyen', 'label': 'Moyen', 'emoji': '😐'},
      {'value': 'mauvais', 'label': 'Mauvais', 'emoji': '😔'},
    ];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Comment vous sentez-vous?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            return ListTile(
              leading: Text(
                option['emoji']!,
                style: const TextStyle(fontSize: 32),
              ),
              title: Text(option['label']!),
              onTap: () async {
                await _indicateurService.sauvegarderIndicateurs(
                  userId,
                  (current ?? IndicateurSante(date: DateTime.now())).copyWith(
                    humeur: option['value'],
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
