import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/dossier_medical_service.dart';
import '../../models/dossier_medical.dart';

class DossierMedicalScreen extends StatefulWidget {
  const DossierMedicalScreen({super.key});

  @override
  State<DossierMedicalScreen> createState() => _DossierMedicalScreenState();
}

class _DossierMedicalScreenState extends State<DossierMedicalScreen> {
  final DossierMedicalService _dossierService = DossierMedicalService();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dossier Médical')),
      body: StreamBuilder<DossierMedical>(
        stream: _dossierService.streamDossierMedical(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final dossier = snapshot.data ?? DossierMedical();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildGroupeSanguinCard(context, userId, dossier),
              const SizedBox(height: 16),
              _buildAllergiesCard(context, userId, dossier),
              const SizedBox(height: 16),
              _buildAntecedentsCard(context, userId, dossier),
              const SizedBox(height: 16),
              _buildContactsUrgenceCard(context, userId, dossier),
              const SizedBox(height: 16),
              _buildTraitementsCard(context, userId, dossier),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGroupeSanguinCard(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.bloodtype, color: Colors.red),
        title: const Text('Groupe sanguin'),
        subtitle: Text(dossier.groupeSanguin ?? 'Non renseigné'),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _showGroupeSanguinDialog(context, userId, dossier),
        ),
      ),
    );
  }

  Widget _buildAllergiesCard(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.warning_amber, color: Colors.orange),
            title: const Text('Allergies'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddAllergieDialog(context, userId),
            ),
          ),
          if (dossier.allergies.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucune allergie renseignée'),
            )
          else
            ...dossier.allergies.map(
              (allergie) => ListTile(
                title: Text(allergie),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      _dossierService.supprimerAllergie(userId, allergie),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAntecedentsCard(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.history, color: Colors.blue),
            title: const Text('Antécédents médicaux'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddAntecedentDialog(context, userId),
            ),
          ),
          if (dossier.antecedents.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun antécédent renseigné'),
            )
          else
            ...dossier.antecedents.map(
              (antecedent) => ListTile(
                title: Text(antecedent),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      _dossierService.supprimerAntecedent(userId, antecedent),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactsUrgenceCard(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.emergency, color: Colors.red),
            title: const Text('Contacts d\'urgence'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddContactDialog(context, userId, dossier),
            ),
          ),
          if (dossier.contactsUrgence.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun contact d\'urgence'),
            )
          else
            ...dossier.contactsUrgence.map(
              (contact) => ListTile(
                title: Text(contact.nom),
                subtitle: Text('${contact.relation} - ${contact.telephone}'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTraitementsCard(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.medication, color: Colors.green),
            title: const Text('Traitements en cours'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () =>
                  _showAddTraitementDialog(context, userId, dossier),
            ),
          ),
          if (dossier.traitements.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun traitement en cours'),
            )
          else
            ...dossier.traitements.map(
              (traitement) => ListTile(
                title: Text(traitement.nom),
                subtitle: Text(
                  '${traitement.dosage} - ${traitement.frequence}',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showGroupeSanguinDialog(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) async {
    String? groupe = dossier.groupeSanguin;
    final groupes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Groupe sanguin'),
        content: DropdownButtonFormField<String>(
          value: groupe,
          items: groupes
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: (value) => groupe = value,
          decoration: const InputDecoration(
            labelText: 'Sélectionnez votre groupe',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              await _dossierService.updateDossierMedical(
                userId,
                dossier.copyWith(groupeSanguin: groupe),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddAllergieDialog(
    BuildContext context,
    String userId,
  ) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une allergie'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Allergie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await _dossierService.ajouterAllergie(userId, controller.text);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddAntecedentDialog(
    BuildContext context,
    String userId,
  ) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un antécédent'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Antécédent médical'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await _dossierService.ajouterAntecedent(
                  userId,
                  controller.text,
                );
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddContactDialog(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) async {
    final nomController = TextEditingController();
    final telController = TextEditingController();
    final relationController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un contact d\'urgence'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: telController,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
            TextField(
              controller: relationController,
              decoration: const InputDecoration(labelText: 'Relation'),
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
              if (nomController.text.isNotEmpty &&
                  telController.text.isNotEmpty) {
                final newContact = ContactUrgence(
                  nom: nomController.text,
                  telephone: telController.text,
                  relation: relationController.text,
                );
                final newContacts = [...dossier.contactsUrgence, newContact];
                await _dossierService.updateDossierMedical(
                  userId,
                  DossierMedical(
                    groupeSanguin: dossier.groupeSanguin,
                    allergies: dossier.allergies,
                    antecedents: dossier.antecedents,
                    contactsUrgence: newContacts,
                    traitements: dossier.traitements,
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTraitementDialog(
    BuildContext context,
    String userId,
    DossierMedical dossier,
  ) async {
    final nomController = TextEditingController();
    final dosageController = TextEditingController();
    final frequenceController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un traitement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Médicament'),
            ),
            TextField(
              controller: dosageController,
              decoration: const InputDecoration(labelText: 'Dosage'),
            ),
            TextField(
              controller: frequenceController,
              decoration: const InputDecoration(labelText: 'Fréquence'),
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
              if (nomController.text.isNotEmpty) {
                final newTraitement = Traitement(
                  nom: nomController.text,
                  dosage: dosageController.text,
                  frequence: frequenceController.text,
                  dateDebut: DateTime.now(),
                );
                final newTraitements = [...dossier.traitements, newTraitement];
                await _dossierService.updateDossierMedical(
                  userId,
                  DossierMedical(
                    groupeSanguin: dossier.groupeSanguin,
                    allergies: dossier.allergies,
                    antecedents: dossier.antecedents,
                    contactsUrgence: dossier.contactsUrgence,
                    traitements: newTraitements,
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}

extension on DossierMedical {
  DossierMedical copyWith({String? groupeSanguin}) {
    return DossierMedical(
      groupeSanguin: groupeSanguin ?? this.groupeSanguin,
      allergies: allergies,
      antecedents: antecedents,
      contactsUrgence: contactsUrgence,
      traitements: traitements,
    );
  }
}
