import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/rendez_vous_service.dart';
import '../../models/rendez_vous.dart';

class RendezVousListScreen extends StatelessWidget {
  const RendezVousListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    final rendezVousService = RendezVousService();

    return Scaffold(
      appBar: AppBar(title: const Text('Rendez-vous')),
      body: StreamBuilder<List<RendezVous>>(
        stream: rendezVousService.streamRendezVousAvenir(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rendezVousList = snapshot.data ?? [];

          if (rendezVousList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun rendez-vous',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rendezVousList.length,
            itemBuilder: (context, index) {
              final rdv = rendezVousList[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(child: Icon(Icons.medical_services)),
                  title: Text(
                    rdv.titre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          'EEEE d MMMM yyyy à HH:mm',
                          'fr_FR',
                        ).format(rdv.dateTime),
                      ),
                      if (rdv.lieu != null) Text('📍 ${rdv.lieu}'),
                      if (rdv.medecin != null) Text('👨‍⚕️ ${rdv.medecin}'),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await rendezVousService.supprimerRendezVous(
                        userId,
                        rdv.id!,
                      );
                    },
                  ),
                  onTap: () => _showRendezVousDetails(context, rdv),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRendezVousDialog(context, userId),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showRendezVousDetails(BuildContext context, RendezVous rdv) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(rdv.titre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${DateFormat('dd/MM/yyyy à HH:mm').format(rdv.dateTime)}',
            ),
            if (rdv.lieu != null) Text('Lieu: ${rdv.lieu}'),
            if (rdv.medecin != null) Text('Médecin: ${rdv.medecin}'),
            if (rdv.description != null) ...[
              const SizedBox(height: 8),
              Text('Description: ${rdv.description}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddRendezVousDialog(
    BuildContext context,
    String userId,
  ) async {
    final titreController = TextEditingController();
    final descController = TextEditingController();
    final lieuController = TextEditingController();
    final medecinController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nouveau rendez-vous'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titreController,
                  decoration: const InputDecoration(labelText: 'Titre *'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: lieuController,
                  decoration: const InputDecoration(labelText: 'Lieu'),
                ),
                TextField(
                  controller: medecinController,
                  decoration: const InputDecoration(labelText: 'Médecin'),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(
                    'Date: ${DateFormat('dd/MM/yyyy').format(selectedDate)}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                ListTile(
                  title: Text('Heure: ${selectedTime.format(context)}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (time != null) {
                      setState(() => selectedTime = time);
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
                  final dateTime = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    selectedTime.hour,
                    selectedTime.minute,
                  );

                  final rdv = RendezVous(
                    titre: titreController.text,
                    description: descController.text.isEmpty
                        ? null
                        : descController.text,
                    dateTime: dateTime,
                    lieu: lieuController.text.isEmpty
                        ? null
                        : lieuController.text,
                    medecin: medecinController.text.isEmpty
                        ? null
                        : medecinController.text,
                  );

                  await RendezVousService().ajouterRendezVous(userId, rdv);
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
