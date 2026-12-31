import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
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

  /// Realistic initial community skill-sharing data.
  static List<SkillRequest> seedRequests() {
    final now = DateTime.now();
    return [
      SkillRequest(
        id: 'req-1',
        title: 'Flutter state management & debugging walkthrough',
        description:
            'Need a 45-minute pairing session to untangle ChangeNotifier rebuilds and offline caching before Friday demo.',
        category: SkillCategory.tech,
        kind: RequestKind.seeking,
        status: RequestStatus.open,
        urgency: RequestUrgency.urgent,
        requesterName: 'Aarav Mehta',
        locationOrMode: 'Online (Meet) or Lab 2',
        preferredSchedule: 'Today, 5:00 PM – 6:30 PM',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(minutes: 40)),
        updates: [
          SkillUpdateEntry(
            id: 'upd-101',
            requestId: 'req-1',
            requestTitle: 'Flutter state management & debugging walkthrough',
            authorName: 'Aarav Mehta',
            message: 'Uploaded minimal repro notes; available after 5 PM.',
            timestamp: now.subtract(const Duration(minutes: 40)),
            statusSnapshot: RequestStatus.open,
          ),
        ],
      ),
      SkillRequest(
        id: 'req-2',
        title: 'Figma component library & auto-layout clinic',
        description:
            'Offering a hands-on session on building reusable Material 3 cards, responsive grids, and handoff tokens.',
        category: SkillCategory.design,
        kind: RequestKind.offering,
        status: RequestStatus.inProgress,
        urgency: RequestUrgency.soon,
        requesterName: 'Diya Nair',
        helperName: 'Rohan Kulkarni',
        locationOrMode: 'Design Studio B',
        preferredSchedule: 'Thu, 4:00 PM',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        updates: [
          SkillUpdateEntry(
            id: 'upd-102',
            requestId: 'req-2',
            requestTitle: 'Figma component library & auto-layout clinic',
            authorName: 'Rohan Kulkarni',
            message: 'Claimed slot and shared 3 sample screens to review together.',
            timestamp: now.subtract(const Duration(hours: 2)),
            statusSnapshot: RequestStatus.inProgress,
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
        status: RequestStatus.open,
        urgency: RequestUrgency.normal,
        requesterName: 'Meera Iyer',
        locationOrMode: 'Campus Cafe / Online',
        preferredSchedule: 'Weekends, 11:00 AM',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 7)),
        updates: [
          SkillUpdateEntry(
            id: 'upd-103',
            requestId: 'req-3',
            requestTitle: 'Conversational Spanish practice for beginners',
            authorName: 'Meera Iyer',
            message: 'Flexible on Saturday or Sunday morning.',
            timestamp: now.subtract(const Duration(hours: 7)),
            statusSnapshot: RequestStatus.open,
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
        title: 'Calculus & linear algebra exam prep',
        description:
            'Need help reviewing eigenvalues and vector spaces with worked examples before Monday quiz.',
        category: SkillCategory.tutoring,
        kind: RequestKind.seeking,
        status: RequestStatus.inProgress,
        urgency: RequestUrgency.urgent,
        requesterName: 'Vikram Joshi',
        helperName: 'Sneha Patel',
        locationOrMode: 'Library Study Pod 4',
        preferredSchedule: 'Tomorrow, 3:30 PM',
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(minutes: 95)),
        updates: [
          SkillUpdateEntry(
            id: 'upd-105',
            requestId: 'req-5',
            requestTitle: 'Calculus & linear algebra exam prep',
            authorName: 'Sneha Patel',
            message: 'Booked Pod 4 for 3:30 PM tomorrow. Bring past paper #2.',
            timestamp: now.subtract(const Duration(minutes: 95)),
            statusSnapshot: RequestStatus.inProgress,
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
