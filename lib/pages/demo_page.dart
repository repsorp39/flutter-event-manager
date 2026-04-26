import 'package:flutter/material.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:event_manager/pages/event_details_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  List<EventModel> _events = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  
  Future<void> _loadEvents() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('events')
          .orderBy('eventDate', descending: true)
          .get();
      
      setState(() {
        _events = snapshot.docs
            .map((doc) => EventModel.fromMap(doc.id, doc.data()!))
            .toList();
      });
    } catch (e) {
      // Erreur chargement événements silencieuse
    }
  }

  Future<void> _clearTestData() async {
    try {
      // Supprimer TOUS les documents des collections de test
      final collections = ['events', 'participations', 'users'];
      
      for (final collectionName in collections) {
        final snapshot = await FirebaseFirestore.instance
            .collection(collectionName)
            .get();
        
        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
      }
      
      await _loadEvents();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toutes les données de test ont été supprimées !')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  Future<void> _createTestEvents() async {
    setState(() => _isLoading = true);
    
    try {
     
      
      await _loadEvents();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Événements de test créés avec succès !')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo - Participation Features'),
        actions: [
          IconButton(
            onPressed: _clearTestData,
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Supprimer les données de test',
          ),
          IconButton(
            onPressed: _createTestEvents,
            icon: _isLoading 
                ? const CircularProgressIndicator()
                : const Icon(Icons.add_circle),
            tooltip: 'Créer des événements de test',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Icon(
              Icons.event,
              size: 60,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Participation Features Demo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Testez les fonctionnalités de participation avec des événements dynamiques',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            
            // Events List
            Expanded(
              child: _events.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.event_busy,
                            size: 80,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucun événement trouvé',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Cliquez sur + pour créer des événements de test',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _events.length,
                      itemBuilder: (context, index) {
                        final event = _events[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(
                                Icons.event,
                                color: Colors.blue.shade800,
                              ),
                            ),
                            title: Text(event.title),
                            subtitle: Text(
                              '${event.eventDate} • ${event.location}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => EventDetailsPage(eventId: event.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
