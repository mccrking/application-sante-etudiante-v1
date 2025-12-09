import 'package:flutter/material.dart';

class RessourcesScreen extends StatefulWidget {
  const RessourcesScreen({super.key});

  @override
  State<RessourcesScreen> createState() => _RessourcesScreenState();
}

class _RessourcesScreenState extends State<RessourcesScreen> {
  String _selectedCountry = 'France';

  final Map<String, Map<String, dynamic>> _emergencyContacts = {
    'France': {
      'color': Colors.blue,
      'contacts': [
        {'name': 'SAMU', 'number': '15', 'desc': 'Urgences médicales'},
        {'name': 'Pompiers', 'number': '18', 'desc': 'Urgences'},
        {'name': 'Police', 'number': '17', 'desc': 'Police secours'},
        {
          'name': 'Numéro d\'urgence européen',
          'number': '112',
          'desc': 'Toutes urgences',
        },
        {
          'name': 'SOS Médecins',
          'number': '3624',
          'desc': 'Consultations à domicile',
        },
        {
          'name': 'Pharmacie de garde',
          'number': '3237',
          'desc': 'Trouver une pharmacie ouverte',
        },
        {
          'name': 'SOS Étudiants',
          'number': '0 806 000 278',
          'desc': 'Soutien psychologique gratuit',
        },
        {
          'name': 'Fil Santé Jeunes',
          'number': '0 800 235 236',
          'desc': 'Santé des jeunes',
        },
      ],
    },
    'Belgique': {
      'color': Colors.red,
      'contacts': [
        {
          'name': 'Urgences médicales',
          'number': '112',
          'desc': 'Numéro d\'urgence européen',
        },
        {
          'name': 'Aide médicale urgente',
          'number': '100',
          'desc': 'Ambulances',
        },
        {'name': 'Pompiers', 'number': '100', 'desc': 'Urgences incendie'},
        {'name': 'Police', 'number': '101', 'desc': 'Police'},
        {
          'name': 'Centre Antipoisons',
          'number': '070 245 245',
          'desc': 'Intoxications',
        },
        {
          'name': 'Télé-Accueil',
          'number': '107',
          'desc': 'Écoute et soutien 24/7',
        },
        {
          'name': 'SOS Étudiants',
          'number': '02 650 40 60',
          'desc': 'Aide universitaire',
        },
      ],
    },
    'Canada': {
      'color': Colors.red,
      'contacts': [
        {
          'name': 'Urgences',
          'number': '911',
          'desc': 'Police, pompiers, ambulance',
        },
        {'name': 'Info-Santé', 'number': '811', 'desc': 'Conseils santé 24/7'},
        {
          'name': 'Tel-Jeunes',
          'number': '1 800 263-2266',
          'desc': 'Aide pour jeunes',
        },
        {
          'name': 'Ligne Aide Abus Aînés',
          'number': '1 888 489-2287',
          'desc': 'Maltraitance',
        },
        {
          'name': 'Centre antipoison',
          'number': '1 800 463-5060',
          'desc': 'Intoxications',
        },
      ],
    },
    'Suisse': {
      'color': Colors.red,
      'contacts': [
        {'name': 'Urgences', 'number': '144', 'desc': 'Ambulances'},
        {'name': 'Police', 'number': '117', 'desc': 'Police'},
        {'name': 'Pompiers', 'number': '118', 'desc': 'Urgences incendie'},
        {
          'name': 'Numéro d\'urgence européen',
          'number': '112',
          'desc': 'Toutes urgences',
        },
        {
          'name': 'La Main Tendue',
          'number': '143',
          'desc': 'Soutien psychologique 24/7',
        },
        {'name': 'Centre Tox', 'number': '145', 'desc': 'Intoxications'},
        {
          'name': 'Pro Juventute',
          'number': '147',
          'desc': 'Conseil pour jeunes',
        },
      ],
    },
    'Maroc': {
      'color': Colors.red,
      'contacts': [
        {'name': 'SAMU', 'number': '141', 'desc': 'Urgences médicales'},
        {'name': 'Police', 'number': '190', 'desc': 'Police secours'},
        {'name': 'Pompiers', 'number': '150', 'desc': 'Urgences incendie'},
        {'name': 'Gendarmerie', 'number': '177', 'desc': 'Gendarmerie royale'},
        {
          'name': 'SOS Médecins Casablanca',
          'number': '0522 98 98 98',
          'desc': 'Consultations',
        },
        {
          'name': 'Centre Anti Poison',
          'number': '0801 000 180',
          'desc': 'Intoxications',
        },
      ],
    },
    'Sénégal': {
      'color': Colors.green,
      'contacts': [
        {'name': 'SAMU', 'number': '1515', 'desc': 'Urgences médicales'},
        {'name': 'Pompiers', 'number': '18', 'desc': 'Urgences incendie'},
        {'name': 'Police', 'number': '17', 'desc': 'Police secours'},
        {
          'name': 'SOS Médecins Dakar',
          'number': '33 889 15 15',
          'desc': 'Consultations',
        },
        {
          'name': 'Centre Antipoison',
          'number': '33 832 73 33',
          'desc': 'Intoxications',
        },
      ],
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ressources Santé'),
        actions: [
          PopupMenuButton<String>(
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_selectedCountry, style: const TextStyle(fontSize: 14)),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
            onSelected: (String country) {
              setState(() {
                _selectedCountry = country;
              });
            },
            itemBuilder: (BuildContext context) {
              return _emergencyContacts.keys.map((String country) {
                return PopupMenuItem<String>(
                  value: country,
                  child: Row(
                    children: [
                      Icon(
                        _selectedCountry == country
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 20,
                        color: _emergencyContacts[country]!['color'],
                      ),
                      const SizedBox(width: 8),
                      Text(country),
                    ],
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            context,
            'Conseils Santé',
            Icons.health_and_safety,
            Colors.teal,
            [
              _buildConseilCard(
                'Sommeil',
                '7-9 heures par nuit recommandées pour les adultes',
              ),
              _buildConseilCard(
                'Hydratation',
                'Boire 1,5 à 2 litres d\'eau par jour',
              ),
              _buildConseilCard(
                'Activité physique',
                'Au moins 30 minutes par jour',
              ),
              _buildConseilCard('Alimentation', '5 fruits et légumes par jour'),
              _buildConseilCard(
                'Santé mentale',
                'N\'hésitez pas à consulter un professionnel',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            'Contacts Utiles - $_selectedCountry',
            Icons.phone,
            _emergencyContacts[_selectedCountry]!['color'],
            (_emergencyContacts[_selectedCountry]!['contacts'] as List)
                .map(
                  (contact) => _buildContactCard(
                    contact['name'],
                    contact['number'],
                    contact['desc'],
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          _buildSection(context, 'Liens Utiles', Icons.link, Colors.orange, [
            _buildLinkCard(
              'Ameli.fr',
              'Assurance maladie',
              'https://www.ameli.fr',
            ),
            _buildLinkCard(
              'Service-Public.fr',
              'Démarches santé',
              'https://www.service-public.fr',
            ),
            _buildLinkCard('Santé.fr', 'Portail santé', 'https://www.sante.fr'),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildConseilCard(String titre, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.lightbulb, color: Colors.amber),
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }

  Widget _buildContactCard(String nom, String numero, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: const Icon(Icons.phone, color: Colors.blue),
        ),
        title: Text(nom, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: Text(
          numero,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }

  Widget _buildLinkCard(String titre, String description, String url) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.open_in_new, color: Colors.orange),
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
