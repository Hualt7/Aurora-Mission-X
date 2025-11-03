import 'package:flutter/material.dart';
import '../services/leaderboard_store.dart';
import '../models/leaderboard_entry.dart';
import '../widgets/starfield_background.dart';
import '../widgets/aurora_button.dart';
import '../ui/spacing.dart';

class LeaderboardScreen extends StatefulWidget {
  final int? initialStage; // Optional: start with a specific stage selected

  const LeaderboardScreen({super.key, this.initialStage});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  int? _selectedStage;
  bool _isLoading = true;
  List<LeaderboardEntry> _entries = [];
  List<int> _availableStages = [];
  
  // 🚨 DEVELOPMENT ONLY - REMOVE BEFORE PUBLIC LAUNCH! 🚨
  static const bool _showDevResetButton = true;

  @override
  void initState() {
    super.initState();
    _selectedStage = widget.initialStage;
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);

    try {
      await LeaderboardStore.load();
      
      final stages = LeaderboardStore.getAvailableStages();
      
      // If no stage selected and we have stages available, select the first one
      if (_selectedStage == null && stages.isNotEmpty) {
        _selectedStage = stages.first;
      }

      final entries = _selectedStage != null
          ? LeaderboardStore.getLeaderboard(_selectedStage!)
          : LeaderboardStore.getAllEntries();

      setState(() {
        _availableStages = stages;
        _entries = entries;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading leaderboard: $e');
      setState(() => _isLoading = false);
    }
  }

  void _selectStage(int? stage) {
    setState(() {
      _selectedStage = stage;
      if (stage != null) {
        _entries = LeaderboardStore.getLeaderboard(stage);
      } else {
        _entries = LeaderboardStore.getAllEntries();
      }
    });
  }

  // 🚨 DEVELOPMENT ONLY - Remove before public launch
  Future<void> _resetLeaderboard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: const Color(0xFFFF0000).withOpacity(0.5),
            width: 2,
          ),
        ),
        title: const Text(
          '⚠️ RESET LEADERBOARD',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: Color(0xFFFF0000),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'This will DELETE ALL leaderboard entries!\n\nThis button is for development only and will be removed before public launch.',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'CANCEL',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: Color(0xFF00E0FF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'RESET',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: Color(0xFFFF0000),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await LeaderboardStore.clearAll();
      _loadLeaderboard();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Leaderboard reset successfully',
              style: TextStyle(fontFamily: 'Orbitron'),
            ),
            backgroundColor: Color(0xFFFF0000),
          ),
        );
      }
    }
  }

  String _getMedalForRank(int rank) {
    if (rank == 1) return '🥇';
    if (rank == 2) return '🥈';
    if (rank == 3) return '🥉';
    return '${rank}';
  }

  Color _getColorForRank(int rank) {
    if (rank == 1) return const Color(0xFFFFD700); // Gold
    if (rank == 2) return const Color(0xFFC0C0C0); // Silver
    if (rank == 3) return const Color(0xFFCD7F32); // Bronze
    return Colors.white70;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Starfield background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          // Nebula gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.3, -0.4),
                  radius: 1.5,
                  colors: [
                    const Color(0x15663399).withOpacity(0.08),
                    const Color(0x0A001133).withOpacity(0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Back button
                      AuroraButton(
                        label: '← BACK',
                        onTap: () => Navigator.pop(context),
                        filled: false,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              '🏆 LEADERBOARD',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Orbitron',
                                letterSpacing: 1.5,
                              ),
                            ),
                            if (_selectedStage != null)
                              Text(
                                'Stage $_selectedStage',
                                style: const TextStyle(
                                  color: Color(0xFF00E0FF),
                                  fontSize: 14,
                                  fontFamily: 'Orbitron',
                                  letterSpacing: 1.2,
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      // 🚨 DEV ONLY: Reset button
                      if (_showDevResetButton)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_forever,
                            color: Color(0xFFFF0000),
                            size: 24,
                          ),
                          onPressed: _resetLeaderboard,
                          tooltip: 'DEV: Reset Leaderboard',
                        ),
                    ],
                  ),
                ),

                Gap.xs,

                // Stage selector
                if (_availableStages.isNotEmpty)
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // All stages option
                        _buildStageChip(
                          label: 'ALL',
                          isSelected: _selectedStage == null,
                          onTap: () => _selectStage(null),
                        ),
                        const SizedBox(width: 8),
                        
                        // Individual stages
                        ..._availableStages.map((stage) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildStageChip(
                            label: 'STAGE $stage',
                            isSelected: _selectedStage == stage,
                            onTap: () => _selectStage(stage),
                          ),
                        )),
                      ],
                    ),
                  ),

                Gap.sm,

                // Leaderboard list
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF00E0FF),
                          ),
                        )
                      : _entries.isEmpty
                          ? _buildEmptyState()
                          : _buildLeaderboardList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00E0FF).withOpacity(0.2)
              : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00E0FF)
                : const Color(0xFF00E0FF).withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00E0FF) : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontFamily: 'Orbitron',
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '📊',
            style: TextStyle(fontSize: 64),
          ),
          Gap.sm,
          const Text(
            'No Times Yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontFamily: 'Orbitron',
              fontWeight: FontWeight.bold,
            ),
          ),
          Gap.xs,
          Text(
            _selectedStage != null
                ? 'Complete Stage $_selectedStage to set a time!'
                : 'Complete stages to start building your leaderboard!',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 13,
              fontFamily: 'Orbitron',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _entries.length,
      itemBuilder: (context, index) {
        final entry = _entries[index];
        final rank = index + 1;
        
        return _buildLeaderboardEntry(entry, rank);
      },
    );
  }

  Widget _buildLeaderboardEntry(LeaderboardEntry entry, int rank) {
    final rankColor = _getColorForRank(rank);
    final isTopThree = rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTopThree
            ? rankColor.withOpacity(0.1)
            : const Color(0x1A0A0F1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTopThree
              ? rankColor.withOpacity(0.4)
              : const Color(0xFF00E0FF).withOpacity(0.2),
          width: isTopThree ? 2 : 1,
        ),
        boxShadow: isTopThree
            ? [
                BoxShadow(
                  color: rankColor.withOpacity(0.2),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 50,
            child: Text(
              _getMedalForRank(rank),
              style: TextStyle(
                color: rankColor,
                fontSize: isTopThree ? 28 : 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Orbitron',
              ),
              textAlign: TextAlign.center,
            ),
          ),

          Gap.sm,

          // Player info and stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Player name
                Text(
                  entry.playerName,
                  style: TextStyle(
                    color: isTopThree ? rankColor : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Orbitron',
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 4),
                
                // Stats row
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    // Stage (if showing all)
                    if (_selectedStage == null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E0FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'S${entry.stage}',
                          style: const TextStyle(
                            color: Color(0xFF00E0FF),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                      ),
                    
                    // Landing speed
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.speed, size: 12, color: Colors.white60),
                        const SizedBox(width: 4),
                        Text(
                          '${entry.landingSpeed.toStringAsFixed(1)} m/s',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                      ],
                    ),
                    
                    // Fuel
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_gas_station, size: 12, color: Colors.white60),
                        const SizedBox(width: 4),
                        Text(
                          '${entry.fuelRemaining.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            fontFamily: 'Orbitron',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 2),
                
                // Date
                Text(
                  entry.formattedDate,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontFamily: 'Orbitron',
                  ),
                ),
              ],
            ),
          ),

          Gap.sm,

          // Time (most important metric)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.formattedTime,
                style: TextStyle(
                  color: isTopThree ? rankColor : const Color(0xFF00E0FF),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Orbitron',
                  letterSpacing: 0.5,
                ),
              ),
              const Text(
                '⏱️',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

