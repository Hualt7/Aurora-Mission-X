import 'package:flutter/material.dart';
import '../widgets/aurora_button.dart';
import '../widgets/aurora_card.dart';
import '../widgets/starfield_background.dart';
import '../ui/spacing.dart';
import '../utils/nav.dart';
import '../data/justitia_data.dart';
import 'dart:math' as math;

/// Landing Site Selection Screen
/// Players must analyze multiple landing zones and choose the optimal site
/// based on terrain analysis, risk assessment, and mission objectives
class LandingSiteSelectionScreen extends StatefulWidget {
  const LandingSiteSelectionScreen({super.key});

  @override
  State<LandingSiteSelectionScreen> createState() =>
      _LandingSiteSelectionScreenState();
}

class _LandingSiteSelectionScreenState
    extends State<LandingSiteSelectionScreen> {
  int? _selectedSite;
  bool _showAnalysis = false;

  final List<LandingSite> _sites = [
    LandingSite(
      id: 1,
      name: 'Alpha Ridge',
      latitude: 23.5,
      longitude: 45.2,
      terrainType: 'Elevated plateau',
      slopeAngle: 3.2,
      boulderDensity: 'Low',
      lighting: 'Excellent (12hrs/day)',
      scientificValue: 'Moderate',
      risk: 'LOW',
      riskColor: Colors.green,
      description:
          'Flat elevated region with excellent visibility. Safe but limited scientific interest.',
      pros: ['Minimal slope', 'Good lighting', 'Low boulder density'],
      cons: ['Limited science potential', 'Far from crater features'],
      recommendation:
          'Recommended for first-time landing practice. Safe and predictable.',
    ),
    LandingSite(
      id: 2,
      name: 'Crimson Basin',
      latitude: -12.8,
      longitude: 178.5,
      terrainType: 'Impact crater floor',
      slopeAngle: 5.8,
      boulderDensity: 'Moderate',
      lighting: 'Good (10hrs/day)',
      scientificValue: 'High',
      risk: 'MEDIUM',
      riskColor: Colors.orange,
      description:
          'Ancient impact crater with exposed subsurface materials. Valuable science target.',
      pros: [
        'High science value',
        'Exposed ancient materials',
        'Moderate conditions'
      ],
      cons: ['Some boulders', 'Moderate slope', 'Crater rim shadows'],
      recommendation:
          'Balanced risk/reward. Good choice for experienced pilots.',
    ),
    LandingSite(
      id: 3,
      name: 'Red Organics Valley',
      latitude: 45.2,
      longitude: -89.3,
      terrainType: 'Organic-rich depression',
      slopeAngle: 12.5,
      boulderDensity: 'High',
      lighting: 'Limited (6hrs/day)',
      scientificValue: 'Extreme',
      risk: 'HIGH',
      riskColor: Colors.red,
      description:
          'Prime science target with concentrated organic compounds. Challenging terrain.',
      pros: [
        'Maximum science value',
        'Unique organic materials',
        'Mission priority target'
      ],
      cons: [
        'Steep slopes',
        'High boulder density',
        'Limited lighting',
        'Narrow landing window'
      ],
      recommendation:
          'High risk, high reward. Only for elite pilots. Mission-critical science.',
    ),
    LandingSite(
      id: 4,
      name: 'Polar Ice Cap',
      latitude: 87.5,
      longitude: 12.0,
      terrainType: 'Polar water-ice deposit',
      slopeAngle: 8.3,
      boulderDensity: 'Very High',
      lighting: 'Poor (3hrs/day)',
      scientificValue: 'Very High',
      risk: 'EXTREME',
      riskColor: const Color(0xFFFF0000),
      description:
          'Water ice deposits at polar region. Extreme difficulty with navigation hazards.',
      pros: ['Water ice samples', 'Unprecedented discovery', 'Mission legacy'],
      cons: [
        'Near-permanent darkness',
        'Dense boulder field',
        'Navigation extremely difficult',
        'High escape risk'
      ],
      recommendation:
          'EXPERT ONLY. Requires perfect execution. Failure probability high.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          const Positioned.fill(
            child: StarfieldBackground(
              starCount: 200,
              twinkle: true,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuroraButton(
                        label: 'BACK',
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.pop(context),
                        filled: false,
                        variant: AuroraButtonVariant.primary,
                        size: AuroraButtonSize.small,
                      ),
                      Gap.md,
                      const Text(
                        'LANDING SITE SELECTION',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00E0FF),
                          letterSpacing: 2,
                        ),
                      ),
                      Gap.xs,
                      Text(
                        'Mission: ${JustitiaData.diameterKm}km asteroid — Gravity: ${JustitiaData.surfaceGravityMps2} m/s²',
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          color: Colors.white60,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                // Mission Brief Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AuroraCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          '⚠️ MISSION BRIEFING',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00E0FF),
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Analyze the landing sites below. Consider terrain slope, boulder density, lighting conditions, and scientific value. Choose wisely—your decision will determine mission success.',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 12,
                            color: Colors.white70,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Gap.md,

                // Landing Sites List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _sites.length,
                    itemBuilder: (context, index) {
                      final site = _sites[index];
                      final isSelected = _selectedSite == site.id;

                      return _buildSiteCard(site, isSelected);
                    },
                  ),
                ),

                // Confirm Selection Button
                if (_selectedSite != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: AuroraButton(
                      label: 'CONFIRM LANDING SITE',
                      onTap: () => _confirmSelection(),
                      filled: true,
                      variant: AuroraButtonVariant.success,
                      size: AuroraButtonSize.medium,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiteCard(LandingSite site, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSite = site.id;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? site.riskColor.withOpacity(0.1)
              : const Color(0xFF0A0F1A).withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? site.riskColor
                : const Color(0xFF00E0FF).withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: site.riskColor.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color:
                              isSelected ? site.riskColor : const Color(0xFF00E0FF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        site.terrainType,
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                // Risk Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: site.riskColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: site.riskColor, width: 1.5),
                  ),
                  child: Text(
                    site.risk,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: site.riskColor,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              site.description,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 12,
                color: Colors.white70,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 12),

            // Technical Data Grid
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildDataPoint('Slope', '${site.slopeAngle}°'),
                _buildDataPoint('Boulders', site.boulderDensity),
                _buildDataPoint('Lighting', site.lighting),
                _buildDataPoint('Science', site.scientificValue),
              ],
            ),

            // Expandable Analysis
            if (isSelected) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.white24),
              const SizedBox(height: 12),

              // Pros
              _buildAnalysisSection('ADVANTAGES', site.pros, Colors.green),
              const SizedBox(height: 12),

              // Cons
              _buildAnalysisSection('CHALLENGES', site.cons, Colors.orange),
              const SizedBox(height: 12),

              // Recommendation
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E0FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF00E0FF).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      color: Color(0xFF00E0FF),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        site.recommendation,
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 11,
                          color: Color(0xFF00E0FF),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataPoint(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 9,
            color: Colors.white38,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 11,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisSection(String title, List<String> points, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        ...points.map((point) => Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 11,
                        color: Colors.white70,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  void _confirmSelection() {
    final selectedSite = _sites.firstWhere((s) => s.id == _selectedSite);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A0F1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selectedSite.riskColor,
            width: 2,
          ),
        ),
        title: Text(
          'SITE CONFIRMED',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: selectedSite.riskColor,
            letterSpacing: 1.5,
          ),
        ),
        content: Text(
          'Landing site "${selectedSite.name}" has been selected.\n\n'
          'Risk Level: ${selectedSite.risk}\n'
          'Scientific Value: ${selectedSite.scientificValue}\n\n'
          'Mission Control has approved your selection. Proceed to landing simulation.',
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 13,
            color: Colors.white70,
            height: 1.5,
          ),
        ),
        actions: [
          AuroraButton(
            label: 'PROCEED TO LANDING',
            onTap: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, selectedSite); // Return to previous screen with selection
            },
            filled: true,
            variant: AuroraButtonVariant.success,
            size: AuroraButtonSize.small,
          ),
        ],
      ),
    );
  }
}

/// Model class for landing site data
class LandingSite {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String terrainType;
  final double slopeAngle;
  final String boulderDensity;
  final String lighting;
  final String scientificValue;
  final String risk;
  final Color riskColor;
  final String description;
  final List<String> pros;
  final List<String> cons;
  final String recommendation;

  LandingSite({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.terrainType,
    required this.slopeAngle,
    required this.boulderDensity,
    required this.lighting,
    required this.scientificValue,
    required this.risk,
    required this.riskColor,
    required this.description,
    required this.pros,
    required this.cons,
    required this.recommendation,
  });
}
