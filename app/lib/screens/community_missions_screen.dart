import 'package:flutter/material.dart';
import '../models/custom_mission.dart';
import '../services/custom_mission_service.dart';
import '../theme/aurora_theme.dart';
import '../widgets/aurora_button.dart';
import 'game_screen.dart';
import 'stage_editor_screen.dart';
import '../routes/fade_route.dart';

class CommunityMissionsScreen extends StatefulWidget {
  const CommunityMissionsScreen({super.key});

  @override
  State<CommunityMissionsScreen> createState() => _CommunityMissionsScreenState();
}

class _CommunityMissionsScreenState extends State<CommunityMissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CustomMission> _popularMissions = [];
  List<CustomMission> _recentMissions = [];
  List<CustomMission> _myMissions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMissions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMissions() async {
    setState(() => _loading = true);

    final popular = await CustomMissionService.getPopularMissions(20);
    final recent = await CustomMissionService.getPublicMissions(limit: 20);

    // TODO: Get current user ID to load their missions
    final my = await CustomMissionService.getMissionsByCreator('');

    setState(() {
      _popularMissions = popular;
      _recentMissions = recent;
      _myMissions = my;
      _loading = false;
    });
  }

  void _playMission(CustomMission mission) {
    // Increment play count
    CustomMissionService.incrementPlayCount(mission.id);

    Navigator.push(
      context,
      FadeRoute(page: GameScreen(mission: mission.config)),
    );
  }

  void _createMission() async {
    final result = await Navigator.push(
      context,
      FadeRoute(page: const StageEditorScreen()),
    );

    if (result == true) {
      _loadMissions(); // Reload missions
    }
  }

  void _editMission(CustomMission mission) async {
    final result = await Navigator.push(
      context,
      FadeRoute(page: StageEditorScreen(existingMission: mission)),
    );

    if (result == true) {
      _loadMissions(); // Reload missions
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F1A), Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AuroraTheme.cyan),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'COMMUNITY MISSIONS',
                      style: TextStyle(
                        color: AuroraTheme.cyan,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Orbitron',
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: AuroraTheme.cyan),
                      onPressed: _createMission,
                      tooltip: 'Create Mission',
                    ),
                  ],
                ),
              ),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AuroraTheme.cyan,
                labelColor: AuroraTheme.cyan,
                unselectedLabelColor: Colors.white60,
                tabs: const [
                  Tab(text: 'POPULAR'),
                  Tab(text: 'RECENT'),
                  Tab(text: 'MY MISSIONS'),
                ],
              ),

              // Content
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AuroraTheme.cyan),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildMissionList(_popularMissions),
                          _buildMissionList(_recentMissions),
                          _buildMyMissionsList(_myMissions),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createMission,
        backgroundColor: AuroraTheme.cyan,
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text(
          'CREATE',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontFamily: 'Orbitron',
          ),
        ),
      ),
    );
  }

  Widget _buildMissionList(List<CustomMission> missions) {
    if (missions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.explore_off,
              size: 64,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'No missions available',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMissions,
      color: AuroraTheme.cyan,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: missions.length,
        itemBuilder: (context, index) {
          return _buildMissionCard(missions[index]);
        },
      ),
    );
  }

  Widget _buildMyMissionsList(List<CustomMission> missions) {
    if (missions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.create,
              size: 64,
              color: Colors.white38,
            ),
            const SizedBox(height: 16),
            const Text(
              'You haven\'t created any missions yet',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
            const SizedBox(height: 16),
            AuroraButton(
              label: 'CREATE YOUR FIRST MISSION',
              onTap: _createMission,
              style: AuroraButtonStyle.filled,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: missions.length,
      itemBuilder: (context, index) {
        return _buildMyMissionCard(missions[index]);
      },
    );
  }

  Widget _buildMissionCard(CustomMission mission) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _playMission(mission),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        mission.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Orbitron',
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.favorite, color: Colors.redAccent, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${mission.likeCount}',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'by ${mission.creatorName}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  mission.description,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatChip(Icons.play_arrow, '${mission.playCount}'),
                    const SizedBox(width: 8),
                    _buildStatChip(Icons.speed, 'G:${mission.config.gravity.toInt()}'),
                    const SizedBox(width: 8),
                    _buildStatChip(Icons.local_gas_station, 'F:${mission.config.startingFuel.toInt()}'),
                    if (mission.config.nightMode) ...[
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.nights_stay, 'Night'),
                    ],
                    if (mission.config.hazardsEnabled) ...[
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.warning, 'Hazards'),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMyMissionCard(CustomMission mission) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    mission.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Orbitron',
                    ),
                  ),
                ),
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white70),
                  color: const Color(0xFF1A1F2E),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.play_arrow, color: AuroraTheme.cyan, size: 20),
                          const SizedBox(width: 8),
                          const Text('Play', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      onTap: () => _playMission(mission),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.edit, color: AuroraTheme.cyan, size: 20),
                          const SizedBox(width: 8),
                          const Text('Edit', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      onTap: () => _editMission(mission),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          Icon(
                            mission.isPublic ? Icons.visibility_off : Icons.visibility,
                            color: AuroraTheme.cyan,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            mission.isPublic ? 'Make Private' : 'Make Public',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      onTap: () async {
                        await CustomMissionService.updateVisibility(
                          mission.id,
                          !mission.isPublic,
                        );
                        _loadMissions();
                      },
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                          const SizedBox(width: 8),
                          const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                        ],
                      ),
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Mission'),
                            content: const Text('Are you sure you want to delete this mission?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await CustomMissionService.deleteMission(mission.id);
                          _loadMissions();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              mission.description,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatChip(Icons.play_arrow, '${mission.playCount}'),
                const SizedBox(width: 8),
                _buildStatChip(Icons.favorite, '${mission.likeCount}'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mission.isPublic
                        ? Colors.greenAccent.withOpacity(0.2)
                        : Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    mission.isPublic ? 'PUBLIC' : 'PRIVATE',
                    style: TextStyle(
                      color: mission.isPublic ? Colors.greenAccent : Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white60),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
