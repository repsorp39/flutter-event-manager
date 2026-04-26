import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:event_manager/models/participate.model.dart';
import 'package:event_manager/models/user.model.dart';
import 'package:event_manager/utils/participate.dart';
import 'package:event_manager/utils/user.dart';
import 'package:event_manager/utils/event.dart';
import 'package:event_manager/theme/app_theme.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventId;

  const EventDetailsPage({
    super.key,
    required this.eventId,
  });

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _allParticipants = [];
  List<UserModel> _filteredParticipants = [];
  bool _isLoading = true;
  EventModel? _event;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadEventData();
    _loadCurrentUser();
    _loadParticipants();
    _searchController.addListener(_filterParticipants);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEventData() async {
    try {
      final event = await EventUtils.getEventById(widget.eventId);
      if (event != null) {
        setState(() {
          _event = event;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur chargement événement : ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userData = await UserUtils.getUserById(user.uid);
        setState(() {
          _currentUser = userData;
        });
      }
    } catch (e) {
      print('Erreur chargement utilisateur courant : $e');
    }
  }

  Future<void> _loadParticipants() async {
    setState(() => _isLoading = true);
    
    try {
      final participations = await _getParticipations();
      final userIds = participations.map((p) => p.userId).toList();
      final users = await UserUtils.getUsersByIds(userIds);
      
      setState(() {
        _allParticipants = users;
        _filteredParticipants = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : ${e.toString()}')),
        );
      }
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

  void _filterParticipants() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredParticipants = _allParticipants.where((user) {
        final fullName = '${user.firstname} ${user.lastname}'.toLowerCase();
        return fullName.contains(query);
      }).toList();
    });
  }

  Future<void> _leaveEvent() async {
    try {
      await ParticipateUtils.cancelParticipation(widget.eventId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vous avez quitté l\'événement')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Icon(Icons.event_available, color: colorScheme.primary, fill: 1),
            const SizedBox(width: 8),
            const Text(
              'EventSync',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back Navigation
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, size: 18, color: colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    'Retour à mes événements',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Two Column Layout
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1024) {
                  // Desktop layout
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildLeftColumn(colorScheme, theme)),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: _buildRightColumn(colorScheme, theme)),
                    ],
                  );
                } else {
                  // Mobile layout
                  return Column(
                    children: [
                      _buildLeftColumn(colorScheme, theme),
                      const SizedBox(height: 24),
                      _buildRightColumn(colorScheme, theme),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftColumn(ColorScheme colorScheme, ThemeData theme) {
    return Column(
      children: [
        _buildEventHeaderCard(colorScheme, theme),
        const SizedBox(height: 24),
        _buildAboutCard(colorScheme, theme),
      ],
    );
  }

  Widget _buildEventHeaderCard(ColorScheme colorScheme, ThemeData theme) {
    return Card(
      elevation: 0,
      child: Column(
        children: [
          // Hero Image
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: _event?.imageUrl != null && _event!.imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.network(
                      _event!.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                colorScheme.primaryContainer,
                                colorScheme.secondaryContainer,
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.event,
                            size: 80,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        );
                      },
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorScheme.primaryContainer,
                          colorScheme.secondaryContainer,
                        ],
                      ),
                    ),
                    child: Icon(
                      Icons.event,
                      size: 80,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.tertiaryFixed,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorScheme.onTertiaryFixed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'En direct',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onTertiaryFixed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _event?.eventType ?? 'Session',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _event?.title ?? 'Chargement...',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    _buildInfoRow(
                      icon: Icons.calendar_today,
                      text: _event?.eventDate ?? 'Date non spécifiée',
                      colorScheme: colorScheme,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      icon: Icons.schedule,
                      text: _event?.time ?? 'Heure non spécifiée',
                      colorScheme: colorScheme,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      icon: Icons.location_on,
                      text: _event?.location ?? 'Lieu non spécifié',
                      colorScheme: colorScheme,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    required ColorScheme colorScheme,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutCard(ColorScheme colorScheme, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'À propos de cette Événement',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _event?.description ?? 'Aucune description disponible pour cet événement.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourcesCard(ColorScheme colorScheme, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ressources de la session',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            _buildResourceItem(
              icon: Icons.description,
              title: 'Keynote_Slides_V2.pdf',
              subtitle: 'Télécharger',
              colorScheme: colorScheme,
              theme: theme,
            ),
            const SizedBox(height: 12),
            _buildResourceItem(
              icon: Icons.code,
              title: 'Demo_Repository_Link',
              subtitle: 'Ouvrir dans un nouvel onglet',
              colorScheme: colorScheme,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required ColorScheme colorScheme,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Icon(
            subtitle == 'Télécharger' ? Icons.download : Icons.open_in_new,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildRightColumn(ColorScheme colorScheme, ThemeData theme) {
    return Column(
      children: [
        _buildParticipantsPanel(colorScheme, theme),
        const SizedBox(height: 24),
        _buildLeaveEventButton(colorScheme, theme),
      ],
    );
  }

  Widget _buildParticipantsPanel(ColorScheme colorScheme, ThemeData theme) {
    return Card(
      child: Container(
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.podcasts, color: colorScheme.tertiaryFixedDim),
                    const SizedBox(width: 8),
                    Text(
                      'Participants en direct',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_allParticipants.length} En ligne',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Search
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher des participants...',
                prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 16),
            
            // Participants List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredParticipants.isEmpty
                      ? Center(
                          child: Text(
                            'Aucun participant trouvé',
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _filteredParticipants.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final user = _filteredParticipants[index];
                            final isCurrentUser = user.id == _currentUser?.id;
                            return _buildParticipantItem(
                              user: user,
                              isCurrentUser: isCurrentUser,
                              colorScheme: colorScheme,
                              theme: theme,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantItem({
    required UserModel user,
    required bool isCurrentUser,
    required ColorScheme colorScheme,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentUser ? colorScheme.surfaceContainerLow : null,
        border: isCurrentUser
            ? Border.all(color: colorScheme.primaryFixed)
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colorScheme.surfaceContainerHighest,
                child: Text(
                  '${user.firstname[0]}${user.lastname[0]}'.toUpperCase(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryFixed,
                    border: Border.all(color: colorScheme.surfaceContainerLowest, width: 2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrentUser 
                      ? 'Vous (${_currentUser?.firstname ?? 'User'} ${_currentUser?.lastname[0] ?? 'U'}.)' 
                      : '${user.firstname} ${user.lastname}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  isCurrentUser ? 'Ingénieur senior' : 'Participant',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          
          // Chat icon (only for other users)
          if (!isCurrentUser)
            Icon(Icons.chat, color: colorScheme.outlineVariant),
        ],
      ),
    );
  }

  Widget _buildLeaveEventButton(ColorScheme colorScheme, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _leaveEvent,
        icon: const Icon(Icons.logout),
        label: const Text('Quitter l\'événement'),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.error,
          foregroundColor: colorScheme.onError,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
