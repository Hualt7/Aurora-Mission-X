import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../models/flight_recording.dart';

/// Service for sharing and importing flight replays
class ReplaySharingService {
  /// Export a replay to a JSON file and share it
  static Future<bool> exportReplay(FlightRecording replay) async {
    try {
      // Convert replay to JSON
      final jsonString = jsonEncode(replay.toJson());

      // Create a temp file
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'replay_stage${replay.stage}_${timestamp}.json';
      final file = File('${directory.path}/$fileName');

      // Write JSON to file
      await file.writeAsString(jsonString);

      // Share the file
      final result = await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Check out my flight replay for Stage ${replay.stage}! '
              'Score: ${replay.finalScore?.toStringAsFixed(0) ?? "N/A"}',
        subject: 'AURORA Mission X - Flight Replay',
      );

      return result.status == ShareResultStatus.success;
    } catch (e) {
      print('Error exporting replay: $e');
      return false;
    }
  }

  /// Import a replay from a JSON file
  static Future<FlightRecording?> importReplay() async {
    try {
      // Let user pick a JSON file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null; // User cancelled
      }

      final file = File(result.files.first.path!);
      final jsonString = await file.readAsString();
      final json = jsonDecode(jsonString) as Map<String, dynamic>;

      // Parse and validate
      final replay = FlightRecording.fromJson(json);

      // Basic validation
      if (replay.frames.isEmpty) {
        throw FormatException('Invalid replay: no frames');
      }

      return replay;
    } catch (e) {
      print('Error importing replay: $e');
      return null;
    }
  }

  /// Save replay to downloads folder (Android/iOS compatible)
  static Future<bool> saveToDownloads(FlightRecording replay) async {
    try {
      // Get downloads directory
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory();
      }

      if (directory == null) {
        print('Could not access downloads directory');
        return false;
      }

      // Create file
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'replay_stage${replay.stage}_${timestamp}.json';
      final file = File('${directory.path}/$fileName');

      // Write JSON
      final jsonString = jsonEncode(replay.toJson());
      await file.writeAsString(jsonString);

      print('Replay saved to: ${file.path}');
      return true;
    } catch (e) {
      print('Error saving to downloads: $e');
      return false;
    }
  }

  /// Copy replay JSON to clipboard
  static String getReplayJSON(FlightRecording replay) {
    return jsonEncode(replay.toJson());
  }

  /// Import replay from JSON string (e.g., from clipboard)
  static FlightRecording? parseReplayJSON(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return FlightRecording.fromJson(json);
    } catch (e) {
      print('Error parsing replay JSON: $e');
      return null;
    }
  }

  /// Validate a replay file
  static bool validateReplay(FlightRecording replay) {
    // Check basic requirements
    if (replay.frames.isEmpty) return false;
    if (replay.stage < 1) return false;

    // Check frame data integrity
    for (final frame in replay.frames) {
      if (frame.timestamp < 0) return false;
      // Could add more validation here
    }

    return true;
  }
}
