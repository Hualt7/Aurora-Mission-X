# Online Leaderboard Implementation Guide 🌐

## Overview
This guide explains how to implement a real-time online leaderboard using Firebase that syncs across all users' devices.

---

## Current State (Local Only)

**Status:** ✅ Implemented
- Leaderboard data stored in `SharedPreferences` (local device only)
- Each user sees only their own scores
- No cross-device synchronization

**Location:** `lib/services/leaderboard_store.dart`

---

## Goal: Global Online Leaderboard

When a player:
1. Completes a stage successfully
2. Moves to the next stage
3. Posts a new high score

**It should:**
- Instantly sync to Firebase Cloud
- Appear on ALL other users' devices
- Show real-time global rankings
- Display when other players beat your score

---

## Implementation Strategy

### Step 1: Firebase Setup

#### 1.1 Add Firebase to Your Project
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init

# Select:
# - Firestore Database
# - Firebase Authentication (optional for player IDs)
```

#### 1.2 Add Firebase Dependencies
Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^3.0.0
  cloud_firestore: ^5.0.0
  firebase_auth: ^5.0.0  # Optional: for user accounts
```

Run:
```bash
flutter pub get
```

#### 1.3 Download Firebase Config Files

1. **Android:** Download `google-services.json`
   - Place in: `android/app/google-services.json`

2. **iOS:** Download `GoogleService-Info.plist`
   - Place in: `ios/Runner/GoogleService-Info.plist`

3. **Update `android/build.gradle`:**
```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
  }
}
```

4. **Update `android/app/build.gradle`:**
```gradle
apply plugin: 'com.google.gms.google-services'
```

---

### Step 2: Firebase Initialization

Create `lib/services/firebase_service.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: kIsWeb
            ? FirebaseOptions(
                apiKey: "YOUR_API_KEY",
                authDomain: "your-project.firebaseapp.com",
                projectId: "your-project-id",
                storageBucket: "your-project.appspot.com",
                messagingSenderId: "123456789",
                appId: "1:123456789:web:abcdef",
              )
            : null, // Uses google-services.json for mobile
      );
      print('✅ Firebase initialized successfully');
    } catch (e) {
      print('❌ Firebase initialization error: $e');
    }
  }
}
```

Update `lib/main.dart`:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const MyApp());
}
```

---

### Step 3: Cloud Firestore Database Structure

```
📁 leaderboards (collection)
  ├─ stage_1 (document)
  │   ├─ entries (array of maps)
  │   │   ├─ { id: "uuid", playerName: "Husain", timeSeconds: 12.5, ... }
  │   │   └─ { id: "uuid", playerName: "Hoor", timeSeconds: 14.2, ... }
  │   └─ lastUpdated (timestamp)
  │
  ├─ stage_2 (document)
  │   ├─ entries (array)
  │   └─ lastUpdated
  ...
  └─ stage_7 (document)
```

**Alternative Structure (Better for Large Scale):**
```
📁 leaderboard_entries (collection)
  ├─ entry_uuid1 (document)
  │   ├─ stage: 1
  │   ├─ playerName: "Husain"
  │   ├─ timeSeconds: 12.5
  │   ├─ landingSpeed: 85.2
  │   ├─ fuelRemaining: 34.0
  │   ├─ compositeScore: 131.7
  │   ├─ timestamp: <Firestore Timestamp>
  │   └─ deviceId: "abc123" (optional)
  ...
```

---

### Step 4: Online Leaderboard Service

Create `lib/services/online_leaderboard_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/leaderboard_entry.dart';

class OnlineLeaderboardService {
  static final _firestore = FirebaseFirestore.instance;
  static const _collection = 'leaderboard_entries';
  static const _maxEntriesPerStage = 100; // Top 100 globally
  
  /// Submit a new leaderboard entry to Firebase
  static Future<bool> submitEntry(LeaderboardEntry entry) async {
    try {
      await _firestore.collection(_collection).doc(entry.id).set({
        'id': entry.id,
        'stage': entry.stage,
        'playerName': entry.playerName,
        'timeSeconds': entry.timeSeconds,
        'landingSpeed': entry.landingSpeed,
        'fuelRemaining': entry.fuelRemaining,
        'compositeScore': entry.compositeScore,
        'timestamp': FieldValue.serverTimestamp(),
      });
      
      print('✅ Leaderboard entry submitted: ${entry.playerName} - Stage ${entry.stage}');
      return true;
    } catch (e) {
      print('❌ Error submitting leaderboard entry: $e');
      return false;
    }
  }
  
  /// Get leaderboard for a specific stage (real-time)
  static Stream<List<LeaderboardEntry>> getLeaderboardStream(int stage) {
    return _firestore
        .collection(_collection)
        .where('stage', isEqualTo: stage)
        .orderBy('compositeScore', descending: false)
        .limit(_maxEntriesPerStage)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LeaderboardEntry.fromJson(doc.data()))
          .toList();
    });
  }
  
  /// Get all leaderboard entries (one-time fetch)
  static Future<List<LeaderboardEntry>> getLeaderboard(int stage) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('stage', isEqualTo: stage)
          .orderBy('compositeScore', descending: false)
          .limit(_maxEntriesPerStage)
          .get();
      
      return snapshot.docs
          .map((doc) => LeaderboardEntry.fromJson(doc.data()))
          .toList();
    } catch (e) {
      print('❌ Error fetching leaderboard: $e');
      return [];
    }
  }
  
  /// Get available stages with entries
  static Future<List<int>> getAvailableStages() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('stage')
          .get();
      
      final stages = snapshot.docs
          .map((doc) => doc.data()['stage'] as int)
          .toSet()
          .toList();
      
      stages.sort();
      return stages;
    } catch (e) {
      print('❌ Error fetching stages: $e');
      return [];
    }
  }
  
  /// Check if player made the top N for a stage
  static Future<int?> getPlayerRank(int stage, String entryId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('stage', isEqualTo: stage)
          .orderBy('compositeScore', descending: false)
          .get();
      
      for (int i = 0; i < snapshot.docs.length; i++) {
        if (snapshot.docs[i].id == entryId) {
          return i + 1; // 1-indexed rank
        }
      }
      
      return null;
    } catch (e) {
      print('❌ Error checking player rank: $e');
      return null;
    }
  }
}
```

---

### Step 5: Update Leaderboard Screen for Real-Time

Update `lib/screens/leaderboard_screen.dart`:

```dart
import 'dart:async';
import '../services/online_leaderboard_service.dart';

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  StreamSubscription<List<LeaderboardEntry>>? _leaderboardSubscription;
  
  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }
  
  @override
  void dispose() {
    _leaderboardSubscription?.cancel();
    super.dispose();
  }
  
  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);
    
    // Cancel previous subscription
    _leaderboardSubscription?.cancel();
    
    // Subscribe to real-time updates
    _leaderboardSubscription = OnlineLeaderboardService
        .getLeaderboardStream(_selectedStage ?? 1)
        .listen((entries) {
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    });
  }
}
```

---

### Step 6: Submit Scores After Landing

Update `lib/widgets/save_score_dialog.dart`:

```dart
Future<void> _saveScore() async {
  if (_nameController.text.trim().isEmpty) {
    // Show error
    return;
  }
  
  final entry = LeaderboardEntry(
    id: const Uuid().v4(),
    stage: widget.stage,
    playerName: _nameController.text.trim(),
    timeSeconds: widget.timeSeconds,
    landingSpeed: widget.landingSpeed,
    fuelRemaining: widget.fuelRemaining,
    timestamp: DateTime.now(),
  );
  
  // Save locally (fallback)
  await LeaderboardStore.addEntry(entry);
  
  // Submit to online leaderboard
  final success = await OnlineLeaderboardService.submitEntry(entry);
  
  if (success && mounted) {
    Navigator.pop(context);
    widget.onSaved?.call();
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Score submitted to global leaderboard! 🌐'),
        backgroundColor: Color(0xFF00E0FF),
      ),
    );
  }
}
```

---

### Step 7: Firestore Security Rules

In Firebase Console > Firestore > Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Leaderboard entries
    match /leaderboard_entries/{entryId} {
      // Anyone can read
      allow read: if true;
      
      // Only allow creating new entries (no updates/deletes)
      allow create: if request.resource.data.keys().hasAll([
        'id', 'stage', 'playerName', 'timeSeconds',
        'landingSpeed', 'fuelRemaining', 'compositeScore'
      ])
      && request.resource.data.stage is int
      && request.resource.data.stage >= 1
      && request.resource.data.stage <= 7
      && request.resource.data.playerName is string
      && request.resource.data.playerName.size() > 0
      && request.resource.data.playerName.size() <= 20;
      
      // Prevent updates and deletes (read-only after creation)
      allow update, delete: if false;
    }
  }
}
```

---

## Testing Strategy

### Local Testing (Before Launch)
1. Set `_showDevResetButton = true` in leaderboard screen
2. Test with multiple accounts/devices
3. Verify real-time sync works
4. Check Firebase Console for data

### Before Public Launch
1. Set `_showDevResetButton = false`
2. Clear all test data from Firebase Console
3. Deploy final Firestore rules
4. Test on multiple devices

---

## Cost Considerations

### Firebase Free Tier (Spark Plan)
- ✅ **50,000 reads/day** - Enough for ~500 users
- ✅ **20,000 writes/day** - ~200 leaderboard submissions
- ✅ **1GB storage** - Millions of entries
- ✅ **10GB/month network** - Sufficient for most apps

### Optimization Tips
1. **Cache Locally:** Still use `SharedPreferences` as cache
2. **Batch Reads:** Fetch top 100, not entire leaderboard
3. **Conditional Updates:** Only sync when score beats previous
4. **Pagination:** Load more entries on scroll

---

## Offline Support

```dart
class HybridLeaderboardService {
  /// Submit entry (tries online first, falls back to local)
  static Future<bool> submitEntry(LeaderboardEntry entry) async {
    // Try online first
    final onlineSuccess = await OnlineLeaderboardService.submitEntry(entry);
    
    // Always save locally (fallback)
    await LeaderboardStore.addEntry(entry);
    
    return onlineSuccess;
  }
  
  /// Get leaderboard (online if available, local if offline)
  static Future<List<LeaderboardEntry>> getLeaderboard(int stage) async {
    try {
      // Try online first
      return await OnlineLeaderboardService.getLeaderboard(stage);
    } catch (e) {
      // Fall back to local
      return LeaderboardStore.getLeaderboard(stage);
    }
  }
}
```

---

## Checklist Before Public Launch

- [ ] Remove `_showDevResetButton` flag
- [ ] Test Firebase connection on Android/iOS
- [ ] Deploy production Firestore rules
- [ ] Clear all test data from Firebase
- [ ] Test offline mode fallback
- [ ] Add loading indicators for network calls
- [ ] Add error handling for failed submissions
- [ ] Test with multiple accounts
- [ ] Verify data appears on all devices
- [ ] Check Firebase quota usage

---

## Next Steps

1. ✅ **Development reset button added**
2. **Set up Firebase project** (30 minutes)
3. **Implement OnlineLeaderboardService** (1-2 hours)
4. **Update UI for real-time sync** (1 hour)
5. **Test with multiple devices** (30 minutes)
6. **Deploy and monitor** (ongoing)

---

**Status:** 📝 Implementation Guide Complete  
**Estimated Time:** 3-4 hours for full implementation  
**Difficulty:** Intermediate

