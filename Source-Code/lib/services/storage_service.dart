import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/chat_message.dart';
import '../models/skill_request.dart';

/// Offline-first local storage for Talenta requests, updates, and theme mode.
class StorageService {
  Future<List<SkillRequest>> loadRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.storageRequestsKey);
      if (raw == null || raw.isEmpty) {
        final seeded = seedRequests();
        await saveRequests(seeded);
        return seeded;
      }
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SkillRequest.fromJson)
          .toList();
    } catch (_) {
      return seedRequests();
    }
  }

  Future<void> saveRequests(List<SkillRequest> requests) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(requests.map((r) => r.toJson()).toList());
      await prefs.setString(AppConstants.storageRequestsKey, encoded);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<ThemeMode> loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(AppConstants.storageThemeModeKey);
      return ThemeMode.values.firstWhere(
        (m) => m.name == value,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.storageThemeModeKey, mode.name);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<({String? email, String? name})> loadAuthSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (
        email: prefs.getString(AppConstants.storageAuthEmailKey),
        name: prefs.getString(AppConstants.storageAuthNameKey),
      );
    } catch (_) {
      return (email: null, name: null);
    }
  }

  Future<void> saveAuthSession({required String email, required String name}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.storageAuthEmailKey, email);
      await prefs.setString(AppConstants.storageAuthNameKey, name);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<void> clearAuthSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.storageAuthEmailKey);
      await prefs.remove(AppConstants.storageAuthNameKey);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<({String bio, List<String> offered, List<String> learning})> loadProfileDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (
        bio: prefs.getString(AppConstants.storageProfileBioKey) ?? AppConstants.defaultBio,
        offered: prefs.getStringList(AppConstants.storageSkillsOfferedKey) ??
            List<String>.from(AppConstants.defaultSkillsOffered),
        learning: prefs.getStringList(AppConstants.storageSkillsLearningKey) ??
            List<String>.from(AppConstants.defaultSkillsLearning),
      );
    } catch (_) {
      return (
        bio: AppConstants.defaultBio,
        offered: List<String>.from(AppConstants.defaultSkillsOffered),
        learning: List<String>.from(AppConstants.defaultSkillsLearning),
      );
    }
  }

  Future<void> saveProfileDetails({
    required String name,
    required String bio,
    required List<String> offered,
    required List<String> learning,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.storageAuthNameKey, name);
      await prefs.setString(AppConstants.storageProfileBioKey, bio);
      await prefs.setStringList(AppConstants.storageSkillsOfferedKey, offered);
      await prefs.setStringList(AppConstants.storageSkillsLearningKey, learning);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<List<ChatThread>> loadChatThreads() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.storageChatThreadsKey);
      if (raw == null || raw.isEmpty) {
        final seeded = seedChatThreads();
        await saveChatThreads(seeded);
        return seeded;
      }
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatThread.fromJson)
          .toList();
    } catch (_) {
      return seedChatThreads();
    }
  }

  Future<void> saveChatThreads(List<ChatThread> threads) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(threads.map((t) => t.toJson()).toList());
      await prefs.setString(AppConstants.storageChatThreadsKey, encoded);
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  Future<Set<String>> loadFavoriteIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(AppConstants.storageFavoriteIdsKey);
      if (list == null) {
        const defaults = {'req-1', 'req-4'};
        await saveFavoriteIds(defaults);
        return Set<String>.from(defaults);
      }
      return list.toSet();
    } catch (_) {
      return {'req-1', 'req-4'};
    }
  }

  Future<void> saveFavoriteIds(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(AppConstants.storageFavoriteIdsKey, ids.toList());
    } catch (_) {
      // Ignore storage write failures in constrained test environments.
    }
  }

  static List<ChatThread> seedChatThreads() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'chat-req-6',
        requestId: 'req-6',
        skillTitle: 'Startup pitch deck & financial model feedback',
        peerName: 'Sneha Patel',
        peerRole: 'Learner • Business',
        category: SkillCategory.business,
        messages: [
          ChatMessage(
            id: 'msg-1',
            senderName: 'Sneha Patel',
            text: 'Hi! Thanks for accepting my pitch deck review request.',
            timestamp: now.subtract(const Duration(minutes: 42)),
            isFromMe: false,
          ),
          ChatMessage(
            id: 'msg-2',
            senderName: 'Aarav Mehta',
            text: 'Happy to help! I reviewed slides 1–6 and have notes on unit economics.',
            timestamp: now.subtract(const Duration(minutes: 30)),
            isFromMe: true,
          ),
          ChatMessage(
            id: 'msg-3',
            senderName: 'Sneha Patel',
            text: 'Awesome — does Tomorrow at 4:00 PM in Incubation Hub still work?',
            timestamp: now.subtract(const Duration(minutes: 12)),
            isFromMe: false,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-req-2',
        requestId: 'req-2',
        skillTitle: 'Digital illustration & Figma layout clinic',
        peerName: 'Diya Nair',
        peerRole: 'Mentor • Art & Design',
        category: SkillCategory.art,
        messages: [
          ChatMessage(
            id: 'msg-4',
            senderName: 'Diya Nair',
            text: 'Welcome to the clinic! Feel free to drop any Figma links before Thursday.',
            timestamp: now.subtract(const Duration(hours: 3)),
            isFromMe: false,
          ),
          ChatMessage(
            id: 'msg-5',
            senderName: 'Aarav Mehta',
            text: 'Thanks Diya! I will share our Talenta card components tonight.',
            timestamp: now.subtract(const Duration(hours: 2, minutes: 20)),
            isFromMe: true,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-req-4',
        requestId: 'req-4',
        skillTitle: 'Acoustic guitar fingerpicking basics',
        peerName: 'Ananya Rao',
        peerRole: 'Mentor • Music',
        category: SkillCategory.music,
        messages: [
          ChatMessage(
            id: 'msg-6',
            senderName: 'Ananya Rao',
            text: 'Great progress today! Keep practicing the Travis picking pattern at 70 BPM.',
            timestamp: now.subtract(const Duration(days: 1)),
            isFromMe: false,
          ),
        ],
      ),
    ];
  }

  /// Realistic initial community skill-sharing data.
  static List<SkillRequest> seedRequests() {
    final now = DateTime.now();
    return [
      SkillRequest(
        id: 'req-1',
        title: 'Flutter state management & debugging walkthrough',
        description:
            'Need a 45-minute pairing session to untangle ChangeNotifier rebuilds and offline caching before Friday demo.',
        category: SkillCategory.technology,
        kind: RequestKind.seeking,
        status: RequestStatus.pending,
        urgency: RequestUrgency.urgent,
        requesterName: 'Aarav Mehta',
        locationOrMode: 'Online (Meet) or Lab 2',
        preferredSchedule: 'Today, 5:00 PM – 6:30 PM',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(minutes: 40)),
        rating: 4.9,
        updates: [
          SkillUpdateEntry(
            id: 'upd-101',
            requestId: 'req-1',
            requestTitle: 'Flutter state management & debugging walkthrough',
            authorName: 'Aarav Mehta',
            message: 'Uploaded minimal repro notes; available after 5 PM.',
            timestamp: now.subtract(const Duration(minutes: 40)),
            statusSnapshot: RequestStatus.pending,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-2',
        title: 'Digital illustration & Figma layout clinic',
        description:
            'Offering a hands-on session on visual storytelling, color harmony, and reusable UI cards.',
        category: SkillCategory.art,
        kind: RequestKind.offering,
        status: RequestStatus.accepted,
        urgency: RequestUrgency.soon,
        requesterName: 'Diya Nair',
        helperName: 'Rohan Kulkarni',
        locationOrMode: 'Design Studio B',
        preferredSchedule: 'Thu, 4:00 PM',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        rating: 4.8,
        updates: [
          SkillUpdateEntry(
            id: 'upd-102',
            requestId: 'req-2',
            requestTitle: 'Digital illustration & Figma layout clinic',
            authorName: 'Rohan Kulkarni',
            message: 'Accepted slot and shared 3 sample screens to review together.',
            timestamp: now.subtract(const Duration(hours: 2)),
            statusSnapshot: RequestStatus.accepted,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-3',
        title: 'Conversational Spanish practice for beginners',
        description:
            'Looking for a 30-minute weekly speaking partner to practice everyday greetings and travel scenarios.',
        category: SkillCategory.languages,
        kind: RequestKind.seeking,
        status: RequestStatus.pending,
        urgency: RequestUrgency.normal,
        requesterName: 'Meera Iyer',
        locationOrMode: 'Campus Cafe / Online',
        preferredSchedule: 'Weekends, 11:00 AM',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 7)),
        rating: 4.7,
        updates: [
          SkillUpdateEntry(
            id: 'upd-103',
            requestId: 'req-3',
            requestTitle: 'Conversational Spanish practice for beginners',
            authorName: 'Meera Iyer',
            message: 'Flexible on Saturday or Sunday morning.',
            timestamp: now.subtract(const Duration(hours: 7)),
            statusSnapshot: RequestStatus.pending,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-4',
        title: 'Acoustic guitar fingerpicking basics',
        description:
            'Completed a 2-session intro on chord transitions and Travis picking patterns for 3 community members.',
        category: SkillCategory.music,
        kind: RequestKind.offering,
        status: RequestStatus.completed,
        urgency: RequestUrgency.normal,
        requesterName: 'Kabir Sen',
        helperName: 'Ananya Rao',
        locationOrMode: 'Music Room 1',
        preferredSchedule: 'Completed',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 1)),
        rating: 5.0,
        updates: [
          SkillUpdateEntry(
            id: 'upd-104',
            requestId: 'req-4',
            requestTitle: 'Acoustic guitar fingerpicking basics',
            authorName: 'Ananya Rao',
            message: 'Session wrapped up! Practice sheet posted for everyone.',
            timestamp: now.subtract(const Duration(days: 1)),
            statusSnapshot: RequestStatus.completed,
            isRead: true,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-5',
        title: 'Morning mobility & bodyweight strength session',
        description:
            'Hosting a 35-minute beginner-friendly posture, stretching, and core workout.',
        category: SkillCategory.fitness,
        kind: RequestKind.offering,
        status: RequestStatus.rejected,
        urgency: RequestUrgency.soon,
        requesterName: 'Vikram Joshi',
        locationOrMode: 'Campus Turf / Online',
        preferredSchedule: 'Tomorrow, 7:00 AM',
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(minutes: 95)),
        rating: 4.9,
        updates: [
          SkillUpdateEntry(
            id: 'upd-105',
            requestId: 'req-5',
            requestTitle: 'Morning mobility & bodyweight strength session',
            authorName: 'Vikram Joshi',
            message: 'Slot declined due to weather reschedule; new slot opening Friday.',
            timestamp: now.subtract(const Duration(minutes: 95)),
            statusSnapshot: RequestStatus.rejected,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-6',
        title: 'Startup pitch deck & financial model feedback',
        description:
            'Looking for a 30-minute review of our 10-slide deck and unit economics before demo day.',
        category: SkillCategory.business,
        kind: RequestKind.seeking,
        status: RequestStatus.accepted,
        urgency: RequestUrgency.urgent,
        requesterName: 'Sneha Patel',
        helperName: 'Aarav Mehta',
        locationOrMode: 'Incubation Hub / Meet',
        preferredSchedule: 'Tomorrow, 4:00 PM',
        createdAt: now.subtract(const Duration(hours: 10)),
        updatedAt: now.subtract(const Duration(minutes: 55)),
        rating: 4.8,
        updates: [
          SkillUpdateEntry(
            id: 'upd-106',
            requestId: 'req-6',
            requestTitle: 'Startup pitch deck & financial model feedback',
            authorName: 'Aarav Mehta',
            message: 'Accepted request and reviewed slides 1–6.',
            timestamp: now.subtract(const Duration(minutes: 55)),
            statusSnapshot: RequestStatus.accepted,
          ),
        ],
      ),
    ];
  }

  static List<CommunityMember> seedMembers() => const [
        CommunityMember(
          name: 'Aarav Mehta',
          role: 'Mobile & Backend Builder',
          skills: ['Flutter', 'Dart', 'REST APIs'],
          availability: 'Evenings after 5 PM',
          sessionsCompleted: 8,
          avgResponseMinutes: 15,
        ),
        CommunityMember(
          name: 'Diya Nair',
          role: 'UI/UX & Product Designer',
          skills: ['Figma', 'Design Systems', 'Prototyping'],
          availability: 'Tue & Thu afternoons',
          sessionsCompleted: 12,
          avgResponseMinutes: 12,
        ),
        CommunityMember(
          name: 'Sneha Patel',
          role: 'Peer Math & CS Tutor',
          skills: ['Linear Algebra', 'Algorithms', 'Python'],
          availability: 'Mon–Fri 3 PM – 6 PM',
          sessionsCompleted: 15,
          avgResponseMinutes: 10,
        ),
        CommunityMember(
          name: 'Kabir Sen',
          role: 'Music & Audio Mentor',
          skills: ['Acoustic Guitar', 'Music Theory', 'Recording'],
          availability: 'Weekends',
          sessionsCompleted: 6,
          avgResponseMinutes: 25,
        ),
        CommunityMember(
          name: 'Meera Iyer',
          role: 'Language & Communication',
          skills: ['Public Speaking', 'Spanish', 'Technical Writing'],
          availability: 'Sat & Sun mornings',
          sessionsCompleted: 9,
          avgResponseMinutes: 18,
        ),
      ];
}
