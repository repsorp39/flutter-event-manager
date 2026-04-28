import 'package:flutter/material.dart';
import 'package:event_manager/utils/event.dart';
import 'package:event_manager/utils/participate.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
  Set<String> _loadingEvents = {};

  Future<void> _toggleParticipation(
    String eventId,
    String eventTitle,
    bool isParticipating,
  ) async {
    setState(() {
      _loadingEvents.add(eventId);
    });

    try {
      if (isParticipating) {
        await ParticipateUtils.cancelParticipation(eventId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Vous avez quitté "$eventTitle"'),
              backgroundColor: const Color(0xFF546E7A),
            ),
          );
        }
      } else {
        await ParticipateUtils.participate(eventId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Vous participez maintenant à "$eventTitle"'),
              backgroundColor: const Color(0xFF1976D2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: const Color(0xFF546E7A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingEvents.remove(eventId);
        });
      }
    }
  }

  void _navigateToEventDetails(Map<String, dynamic> event) {
    // À implémenter: navigation vers la page de détails
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Détails de "${event['title']}" - À implémenter'),
        backgroundColor: const Color(0xFF1976D2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: EventUtils.listEventsWithDetails(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Color(0xFF546E7A),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur: ${snapshot.error}',
                    style: const TextStyle(color: Color(0xFF37474F)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1976D2)),
            );
          }

          final eventsData = snapshot.data!;

          if (eventsData.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    size: 64,
                    color: Color(0xFF546E7A),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Aucun événement disponible',
                    style: TextStyle(fontSize: 18, color: Color(0xFF546E7A)),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {},
            color: const Color(0xFF1976D2),
            child: CustomScrollView(
              slivers: [
                // En-tête introductif
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1976D2), Color(0xFF1A237E)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.explore_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Découvrez les événements',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Parcourez la liste des événements disponibles et rejoignez ceux qui vous intéressent. '
                          'Participez à des rencontres uniques et créez des souvenirs inoubliables !',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${eventsData.length} événement${eventsData.length > 1 ? 's' : ''} disponible${eventsData.length > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Liste des événements
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final event = eventsData[index];
                      final isParticipating = (event['participants'] as List)
                          .contains(_currentUserId);
                      final isLoading = _loadingEvents.contains(event['id']);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: Colors.white,
                        child: InkWell(
                          onTap: () => _navigateToEventDetails(event),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Titre avec flèche
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        event['title'],
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1A237E),
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 28,
                                      color: Color(0xFF1976D2),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Auteur
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline,
                                      size: 16,
                                      color: Color(0xFF1976D2),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Organisé par ${event['author']['firstname']} ${event['author']['name']}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF546E7A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Date
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 16,
                                      color: Color(0xFF1976D2),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      event['eventDate'],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF546E7A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Description
                                Text(
                                  event['description'],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF37474F),
                                    height: 1.4,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 16),

                                // Participants
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.people_outline,
                                      size: 16,
                                      color: Color(0xFF1976D2),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${(event['participants'] as List).length} participant${(event['participants'] as List).length > 1 ? 's' : ''}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF546E7A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Bouton Rejoindre/Quitter avec loader
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => _toggleParticipation(
                                            event['id'],
                                            event['title'],
                                            isParticipating,
                                          ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isParticipating
                                          ? Colors.red
                                          : Colors.green,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      elevation: 2,
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            isParticipating
                                                ? 'QUITTER'
                                                : 'REJOINDRE',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }, childCount: eventsData.length),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
