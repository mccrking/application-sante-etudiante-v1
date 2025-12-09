import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/rappel_service.dart';
import '../../models/rappel.dart';
import 'package:intl/intl.dart';

class RappelsScreen extends StatelessWidget {
  const RappelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    final rappelService = RappelService();

    return Scaffold(
      appBar: AppBar(title: const Text('Rappels Santé')),
      body: StreamBuilder<List<Rappel>>(
        stream: rappelService.streamRappels(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rappels = snapshot.data ?? [];

          if (rappels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun rappel',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rappels.length,
            itemBuilder: (context, index) {
              final rappel = rappels[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getTypeColor(rappel.type),
                    child: Icon(_getTypeIcon(rappel.type), color: Colors.white),
                  ),
                  title: Text(rappel.titre),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🕐 ${DateFormat('HH:mm').format(rappel.heureRappel)}',
                      ),
                      Text(_getJoursText(rappel.joursSemaine)),
                    ],
                  ),
                  trailing: Switch(
                    value: rappel.actif,
                    onChanged: (value) async {
                      await rappelService.toggleRappel(
                        userId,
                        rappel.id!,
                        value,
                      );
                    },
                  ),
                  onLongPress: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Supprimer'),
                        content: const Text('Supprimer ce rappel?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await rappelService.supprimerRappel(userId, rappel.id!);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRappelDialog(context, userId),
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'medicament':
        return Colors.red;
      case 'hydratation':
        return Colors.blue;
      case 'sommeil':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'medicament':
        return Icons.medication;
      case 'hydratation':
        return Icons.water_drop;
      case 'sommeil':
        return Icons.bedtime;
      default:
        return Icons.notifications;
    }
  }

  String _getJoursText(List<int> jours) {
    if (jours.length == 7) return 'Tous les jours';
    if (jours.length == 5 && !jours.contains(6) && !jours.contains(7)) {
      return 'En semaine';
    }
    final noms = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return jours.map((j) => noms[j - 1]).join(', ');
  }

  Future<void> _showAddRappelDialog(BuildContext context, String userId) async {
    final titreController = TextEditingController();
    String type = 'medicament';
    TimeOfDay heure = TimeOfDay.now();
    List<int> joursSemaine = [1, 2, 3, 4, 5, 6, 7];

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nouveau rappel'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titreController,
                  decoration: const InputDecoration(labelText: 'Titre *'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(
                      value: 'medicament',
                      child: Text('Médicament'),
                    ),
                    DropdownMenuItem(
                      value: 'hydratation',
                      child: Text('Hydratation'),
                    ),
                    DropdownMenuItem(value: 'sommeil', child: Text('Sommeil')),
                    DropdownMenuItem(value: 'autre', child: Text('Autre')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => type = value);
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Heure: ${heure.format(context)}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: heure,
                    );
                    if (time != null) {
                      setState(() => heure = time);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () async {
                if (titreController.text.isNotEmpty) {
                  final now = DateTime.now();
                  final dateTime = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    heure.hour,
                    heure.minute,
                  );

                  final rappel = Rappel(
                    titre: titreController.text,
                    type: type,
                    heureRappel: dateTime,
                    joursSemaine: joursSemaine,
                  );

                  await RappelService().ajouterRappel(userId, rappel);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
