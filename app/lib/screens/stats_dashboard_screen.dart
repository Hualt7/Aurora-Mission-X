import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'dart:math' as math;
import '../theme/aurora_theme.dart';
import '../widgets/aurora_background.dart';
import '../models/flight_recording.dart';

class StatsDashboardScreen extends StatelessWidget {
  final FlightRecording recording;

  const StatsDashboardScreen({super.key, required this.recording});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AuroraBackground(),
          SafeArea(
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FLIGHT ANALYSIS',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: AuroraTheme.cyan,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                            ),
                            Text(
                              'Stage ${recording.stage} - ${recording.successful ? "SUCCESS" : "FAILED"}',
                              style: TextStyle(
                                color: recording.successful ? Colors.greenAccent : Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Summary stats
                        _buildSummaryCard(),
                        const SizedBox(height: 16),

                        // Flight path visualization
                        _buildSectionTitle('FLIGHT PATH'),
                        const SizedBox(height: 8),
                        _buildFlightPathCard(),
                        const SizedBox(height: 16),

                        // Fuel efficiency graph
                        _buildSectionTitle('FUEL USAGE'),
                        const SizedBox(height: 8),
                        _buildFuelGraphCard(),
                        const SizedBox(height: 16),

                        // Speed graph
                        _buildSectionTitle('VELOCITY PROFILE'),
                        const SizedBox(height: 8),
                        _buildSpeedGraphCard(),
                        const SizedBox(height: 16),

                        // Input analysis
                        _buildSectionTitle('INPUT ANALYSIS'),
                        const SizedBox(height: 8),
                        _buildInputAnalysisCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AuroraTheme.cyan,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildStatRow('Duration', '${recording.duration.toStringAsFixed(1)}s'),
          _buildStatRow('Total Frames', '${recording.frames.length}'),
          _buildStatRow('Final Score', recording.finalScore.toStringAsFixed(0)),
          _buildStatRow('Recorded', _formatDate(recording.recordedAt)),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AuroraTheme.cyan,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightPathCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: CustomPaint(
        painter: FlightPathPainter(recording.flightPath),
        child: Container(),
      ),
    );
  }

  Widget _buildFuelGraphCard() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: CustomPaint(
        painter: FuelGraphPainter(recording.frames),
        child: Container(),
      ),
    );
  }

  Widget _buildSpeedGraphCard() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: CustomPaint(
        painter: SpeedGraphPainter(recording.frames),
        child: Container(),
      ),
    );
  }

  Widget _buildInputAnalysisCard() {
    // Calculate input statistics
    int thrustCount = 0;
    int leftCount = 0;
    int rightCount = 0;

    for (final frame in recording.frames) {
      if (frame.thrustPressed) thrustCount++;
      if (frame.leftPressed) leftCount++;
      if (frame.rightPressed) rightCount++;
    }

    final totalFrames = recording.frames.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AuroraTheme.cyan.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildInputBar('🔥 Thrust', thrustCount, totalFrames, Colors.cyanAccent),
          const SizedBox(height: 8),
          _buildInputBar('⬅️ Left', leftCount, totalFrames, Colors.orangeAccent),
          const SizedBox(height: 8),
          _buildInputBar('➡️ Right', rightCount, totalFrames, Colors.orangeAccent),
        ],
      ),
    );
  }

  Widget _buildInputBar(String label, int count, int total, Color color) {
    final percentage = (count / total * 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: count / total,
          backgroundColor: Colors.white.withOpacity(0.1),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// Custom painter for flight path
class FlightPathPainter extends CustomPainter {
  final List<Vector2> path;

  FlightPathPainter(this.path);

  @override
  void paint(Canvas canvas, Size size) {
    if (path.isEmpty) {
      // Draw "No path data" message
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'No flight path data',
          style: TextStyle(color: Colors.white60, fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset((size.width - textPainter.width) / 2, (size.height - textPainter.height) / 2),
      );
      return;
    }

    // Find bounds
    double minX = path.first.x;
    double maxX = path.first.x;
    double minY = path.first.y;
    double maxY = path.first.y;

    for (final point in path) {
      minX = math.min(minX, point.x);
      maxX = math.max(maxX, point.x);
      minY = math.min(minY, point.y);
      maxY = math.max(maxY, point.y);
    }

    // Add padding
    final padding = 40.0;
    final rangeX = math.max(maxX - minX, 1.0); // Prevent division by zero
    final rangeY = math.max(maxY - minY, 1.0); // Prevent division by zero

    // Draw path
    final pathPaint = Paint()
      ..color = const Color(0xFF00E0FF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pathLine = Path();
    for (int i = 0; i < path.length; i++) {
      final x = padding + (path[i].x - minX) / rangeX * (size.width - 2 * padding);
      final y = padding + (path[i].y - minY) / rangeY * (size.height - 2 * padding);

      if (i == 0) {
        pathLine.moveTo(x, y);
      } else {
        pathLine.lineTo(x, y);
      }
    }

    canvas.drawPath(pathLine, pathPaint);

    // Draw start and end markers
    final startX = padding + (path.first.x - minX) / rangeX * (size.width - 2 * padding);
    final startY = padding + (path.first.y - minY) / rangeY * (size.height - 2 * padding);
    final endX = padding + (path.last.x - minX) / rangeX * (size.width - 2 * padding);
    final endY = padding + (path.last.y - minY) / rangeY * (size.height - 2 * padding);

    final startPaint = Paint()..color = Colors.greenAccent;
    canvas.drawCircle(Offset(startX, startY), 5, startPaint);

    final endPaint = Paint()..color = Colors.redAccent;
    canvas.drawCircle(Offset(endX, endY), 5, endPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for fuel graph
class FuelGraphPainter extends CustomPainter {
  final List<FlightFrame> frames;

  FuelGraphPainter(this.frames);

  @override
  void paint(Canvas canvas, Size size) {
    if (frames.isEmpty) return;

    final padding = 40.0;
    final rightPadding = 20.0;
    final graphWidth = size.width - padding - rightPadding;
    final graphHeight = size.height - 2 * padding;

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1;

    // Y-axis
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );

    // X-axis
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - rightPadding, size.height - padding),
      axisPaint,
    );

    // Draw fuel line
    final fuelPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fuelPath = Path();
    for (int i = 0; i < frames.length; i++) {
      final x = padding + (i / (frames.length - 1)) * graphWidth;
      final y = size.height - padding - (frames[i].fuel / 100) * graphHeight;

      if (i == 0) {
        fuelPath.moveTo(x, y);
      } else {
        fuelPath.lineTo(x, y);
      }
    }

    canvas.drawPath(fuelPath, fuelPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for speed graph
class SpeedGraphPainter extends CustomPainter {
  final List<FlightFrame> frames;

  SpeedGraphPainter(this.frames);

  @override
  void paint(Canvas canvas, Size size) {
    if (frames.isEmpty) return;

    final padding = 40.0;
    final rightPadding = 20.0;
    final graphWidth = size.width - padding - rightPadding;
    final graphHeight = size.height - 2 * padding;

    // Find max speed
    double maxSpeed = 0;
    for (final frame in frames) {
      final speed = frame.velocity.length;
      maxSpeed = math.max(maxSpeed, speed);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1;

    // Y-axis
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );

    // X-axis
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - rightPadding, size.height - padding),
      axisPaint,
    );

    // Draw speed line
    final speedPaint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final speedPath = Path();
    for (int i = 0; i < frames.length; i++) {
      final speed = frames[i].velocity.length;
      final x = padding + (i / (frames.length - 1)) * graphWidth;
      final y = size.height - padding - (speed / maxSpeed) * graphHeight;

      if (i == 0) {
        speedPath.moveTo(x, y);
      } else {
        speedPath.lineTo(x, y);
      }
    }

    canvas.drawPath(speedPath, speedPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
