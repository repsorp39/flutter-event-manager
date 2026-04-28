import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:event_manager/models/participate.model.dart';
import 'package:event_manager/models/user.model.dart';
import 'package:event_manager/utils/participate.dart';
import 'package:event_manager/utils/user.dart';
import 'package:event_manager/utils/event.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventId;

  const EventDetailsPage({super.key, required this.eventId});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  List<UserModel> _participants = [];
  bool _isLoading = true;
  bool _isLeaving = false;
  EventModel? _event;
  UserModel? _currentUser;
  bool _isParticipating = false;
  String _authorName = '';

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    try {
      // Charger l'utilisateur courant
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userData = await UserUtils.getUserById(user.uid);
        setState(() {
          _currentUser = userData;
        });
      }

      // Charger l'événement
      final event = await EventUtils.getEventById(widget.eventId);
      if (event != null) {
        setState(() {
          _event = event;
        });

        // Charger le nom de l'auteur
        if (event.authorId.isNotEmpty) {
          final author = await UserUtils.getUserById(event.authorId);
          if (author != null) {
            setState(() {
              _authorName = '${author.firstname} ${author.lastname}';
            });
          }
        }
      }

      // Charger les participants
      await _loadParticipants();

      // Vérifier la participation
      final isParticipating = await ParticipateUtils.isParticipating(
        widget.eventId,
      );
      setState(() {
        _isParticipating = isParticipating;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${e.toString()}'),
            backgroundColor: const Color(0xFF546E7A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadParticipants() async {
    try {
      final participations = await _getParticipations();
      final userIds = participations.map((p) => p.userId).toList();

      if (userIds.isNotEmpty) {
        final users = await UserUtils.getUsersByIds(userIds);
        setState(() {
          _participants = users;
        });
      } else {
        setState(() {
          _participants = [];
        });
      }
    } catch (e) {
      print('Erreur chargement participants : $e');
      setState(() {
        _participants = [];
      });
    }
  }

  Future<List<ParticipateModel>> _getParticipations() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('participations')
        .where('eventId', isEqualTo: widget.eventId)
        .get();

    return snapshot.docs
        .map((doc) => ParticipateModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> _toggleParticipation() async {
    setState(() => _isLeaving = true);

    try {
      if (_isParticipating) {
        await ParticipateUtils.cancelParticipation(widget.eventId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vous avez quitté l\'événement'),
              backgroundColor: Color(0xFF546E7A),
            ),
          );
          setState(() {
            _isParticipating = false;
          });
          await _loadParticipants();
        }
      } else {
        await ParticipateUtils.participate(widget.eventId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vous participez maintenant à cet événement'),
              backgroundColor: Color(0xFF1976D2),
            ),
          );
          setState(() {
            _isParticipating = true;
          });
          await _loadParticipants();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${e.toString()}'),
            backgroundColor: const Color(0xFF546E7A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLeaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1976D2)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Détails',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1976D2)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec gradient
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1976D2), Color(0xFF1A237E)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _event?.eventDate ?? 'Date à venir',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _event?.title ?? 'Chargement...',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 16,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Organisé par $_authorName',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section Description
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.description, color: Color(0xFF1976D2)),
                            SizedBox(width: 8),
                            Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _event?.description ??
                              'Aucune description disponible.',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF546E7A),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section Participants
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.people, color: Color(0xFF1976D2)),
                                SizedBox(width: 8),
                                Text(
                                  'Participants',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1976D2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_participants.length}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _participants.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: Text(
                                    'Aucun participant pour le moment',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF90A4AE),
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _participants.length,
                                separatorBuilder: (context, index) =>
                                    const Divider(color: Color(0xFFE8ECF1)),
                                itemBuilder: (context, index) {
                                  final user = _participants[index];
                                  final isCurrentUser =
                                      user.id == _currentUser?.id;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF1976D2),
                                                Color(0xFF1A237E),
                                              ],
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${user.firstname[0]}${user.lastname[0]}'
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                isCurrentUser
                                                    ? '${user.firstname} ${user.lastname} (Vous)'
                                                    : '${user.firstname} ${user.lastname}',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF1A237E),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                isCurrentUser
                                                    ? 'Organisateur'
                                                    : 'Participant',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF90A4AE),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isCurrentUser)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8ECF1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Text(
                                              'Vous',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF1976D2),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bouton d'action
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLeaving ? null : _toggleParticipation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isParticipating
                            ? Colors.red
                            : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                      child: _isLeaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isParticipating
                                      ? Icons.exit_to_app
                                      : Icons.add_circle_outline,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isParticipating ? 'QUITTER' : 'REJOINDRE',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
