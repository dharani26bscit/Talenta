import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/chat_message.dart';
import '../models/skill_request.dart';
import '../services/storage_service.dart';

/// Direction filter for viewing Sent vs Received requests.
enum RequestDirection {
  all('All'),
  sent('Sent'),
  received('Received');

  const RequestDirection(this.label);

  final String label;
}

/// Central state container for Talenta skill-sharing requests and updates.
class TalentaProvider extends ChangeNotifier {
  TalentaProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<SkillRequest> _requests = StorageService.seedRequests();
  List<ChatThread> _chatThreads = StorageService.seedChatThreads();
  Set<String> _favoriteIds = {'req-1', 'req-4'};
  final List<CommunityMember> _members = StorageService.seedMembers();
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;
  String? _currentUserEmail;
  String? _currentUserName;
  String _currentUserBio = AppConstants.defaultBio;
  List<String> _skillsOffered = List<String>.from(AppConstants.defaultSkillsOffered);
  List<String> _skillsLearning = List<String>.from(AppConstants.defaultSkillsLearning);

  String _searchQuery = '';
  RequestDirection _directionFilter = RequestDirection.all;
  RequestStatus? _statusFilter;
  SkillCategory? _categoryFilter;

  List<SkillRequest> get allRequests => List.unmodifiable(_requests);
  List<ChatThread> get chatThreads => List.unmodifiable(_chatThreads);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<SkillRequest> get favoriteRequests =>
      _requests.where((r) => _favoriteIds.contains(r.id)).toList();

  bool isFavorite(String requestId) => _favoriteIds.contains(requestId);
  List<CommunityMember> get members => List.unmodifiable(_members);
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;
  bool get isAuthenticated => _currentUserEmail != null && _currentUserEmail!.isNotEmpty;
  String get currentUserEmail => _currentUserEmail ?? '';
  String get currentUserName => _currentUserName ?? AppConstants.defaultMemberName;
  String get currentUserBio => _currentUserBio;
  List<String> get skillsOffered => List.unmodifiable(_skillsOffered);
  List<String> get skillsLearning => List.unmodifiable(_skillsLearning);
  String get searchQuery => _searchQuery;
  RequestDirection get directionFilter => _directionFilter;
  RequestStatus? get statusFilter => _statusFilter;
  SkillCategory? get categoryFilter => _categoryFilter;

  int get openCount => _requests.where((r) => r.status == RequestStatus.pending).length;
  int get inProgressCount => _requests.where((r) => r.status == RequestStatus.accepted).length;
  int get rejectedCount => _requests.where((r) => r.status == RequestStatus.rejected).length;
  int get completedCount => _requests.where((r) => r.status == RequestStatus.completed).length;
  int get urgentOpenCount => _requests
      .where((r) => r.status == RequestStatus.pending && r.urgency == RequestUrgency.urgent)
      .length;

  /// All updates flattened newest-first across all skill-sharing threads.
  List<SkillUpdateEntry> get allUpdates {
    final entries = _requests.expand((r) => r.updates).toList();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  int get unreadUpdateCount => allUpdates.where((u) => !u.isRead).length;

  List<SkillRequest> get filteredRequests {
    final filtered = _requests.where((req) {
      if (_directionFilter == RequestDirection.sent && !req.isSentBy(currentUserName)) {
        return false;
      }
      if (_directionFilter == RequestDirection.received && req.isSentBy(currentUserName)) {
        return false;
      }
      if (_statusFilter != null && req.status != _statusFilter) {
        return false;
      }
      if (_categoryFilter != null && req.category != _categoryFilter) {
        return false;
      }
      return req.matchesSearch(_searchQuery);
    }).toList();

    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  List<SkillRequest> get priorityRequests {
    final active = _requests
        .where((r) => r.status == RequestStatus.pending || r.status == RequestStatus.accepted)
        .toList();
    active.sort((a, b) {
      final urgencyCompare = b.urgency.index.compareTo(a.urgency.index);
      if (urgencyCompare != 0) return urgencyCompare;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return active.take(4).toList();
  }

  Future<void> initialize() async {
    _requests = await _storage.loadRequests();
    _themeMode = await _storage.loadThemeMode();
    final session = await _storage.loadAuthSession();
    _currentUserEmail = session.email;
    _currentUserName = session.name;
    final profile = await _storage.loadProfileDetails();
    _currentUserBio = profile.bio;
    _skillsOffered = profile.offered;
    _skillsLearning = profile.learning;
    _chatThreads = await _storage.loadChatThreads();
    _favoriteIds = await _storage.loadFavoriteIds();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleFavorite(String requestId) async {
    final next = Set<String>.from(_favoriteIds);
    if (!next.add(requestId)) {
      next.remove(requestId);
    }
    _favoriteIds = next;
    notifyListeners();
    await _storage.saveFavoriteIds(_favoriteIds);
  }

  /// Opens an existing chat thread for a skill request or creates one locally.
  ChatThread openOrCreateThreadForRequest(SkillRequest request) {
    final existing = _chatThreads
        .where((t) => t.requestId == request.id)
        .firstOrNull;
    if (existing != null) return existing;

    final now = DateTime.now();
    final newThread = ChatThread(
      id: 'chat-${request.id}',
      requestId: request.id,
      skillTitle: request.title,
      peerName: request.mentorName,
      peerRole: '${request.category.label} • ${request.kind.label}',
      category: request.category,
      messages: [
        ChatMessage(
          id: 'msg-${now.microsecondsSinceEpoch}',
          senderName: request.mentorName,
          text: 'Connected on "${request.title}". Say hi to coordinate your session!',
          timestamp: now,
          isFromMe: false,
        ),
      ],
    );
    _chatThreads = [newThread, ..._chatThreads];
    notifyListeners();
    _storage.saveChatThreads(_chatThreads);
    return newThread;
  }

  /// Sends a local demo chat message in a connected learner/mentor thread.
  Future<void> sendChatMessage({
    required String threadId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    final message = ChatMessage(
      id: 'msg-${now.microsecondsSinceEpoch}',
      senderName: currentUserName,
      text: trimmed,
      timestamp: now,
      isFromMe: true,
    );

    _chatThreads = _chatThreads.map((thread) {
      if (thread.id != threadId) return thread;
      return thread.copyWith(messages: [...thread.messages, message]);
    }).toList();
    notifyListeners();
    await _storage.saveChatThreads(_chatThreads);
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required List<String> offered,
    required List<String> learning,
  }) async {
    final cleanName = name.trim().isEmpty ? currentUserName : name.trim();
    final cleanBio = bio.trim().isEmpty ? AppConstants.defaultBio : bio.trim();
    _currentUserName = cleanName;
    _currentUserBio = cleanBio;
    _skillsOffered = offered.where((s) => s.trim().isNotEmpty).map((s) => s.trim()).toList();
    _skillsLearning = learning.where((s) => s.trim().isNotEmpty).map((s) => s.trim()).toList();
    notifyListeners();
    await _storage.saveProfileDetails(
      name: cleanName,
      bio: cleanBio,
      offered: _skillsOffered,
      learning: _skillsLearning,
    );
  }

  /// Authenticates a user with demo credentials or any valid email/password.
  Future<void> loginDemo({
    required String email,
    String? name,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final resolvedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : (normalizedEmail == AppConstants.demoEmail
            ? AppConstants.demoName
            : _nameFromEmail(normalizedEmail));
    _currentUserEmail = normalizedEmail;
    _currentUserName = resolvedName;
    notifyListeners();
    await _storage.saveAuthSession(email: normalizedEmail, name: resolvedName);
  }

  /// Registers a new demo user account and signs them in immediately.
  Future<void> signUpDemo({
    required String name,
    required String email,
  }) async {
    await loginDemo(email: email, name: name);
  }

  /// Signs out of the current demo session and returns to the login screen.
  Future<void> logout() async {
    _currentUserEmail = null;
    _currentUserName = null;
    notifyListeners();
    await _storage.clearAuthSession();
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first;
    if (local.isEmpty) return AppConstants.defaultMemberName;
    return local[0].toUpperCase() + local.substring(1);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDirectionFilter(RequestDirection direction) {
    _directionFilter = direction;
    notifyListeners();
  }

  void setStatusFilter(RequestStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCategoryFilter(SkillCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _directionFilter = RequestDirection.all;
    _statusFilter = null;
    _categoryFilter = null;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> addRequest({
    required String title,
    required String description,
    required SkillCategory category,
    required RequestKind kind,
    required RequestUrgency urgency,
    required String requesterName,
    required String locationOrMode,
    required String preferredSchedule,
  }) async {
    final now = DateTime.now();
    final id = 'req-${now.microsecondsSinceEpoch}';
    final initialUpdate = SkillUpdateEntry(
      id: 'upd-${now.microsecondsSinceEpoch}',
      requestId: id,
      requestTitle: title.trim(),
      authorName: requesterName.trim().isEmpty ? AppConstants.defaultMemberName : requesterName.trim(),
      message: '${kind.label} posted • $preferredSchedule ($locationOrMode)',
      timestamp: now,
      statusSnapshot: RequestStatus.pending,
    );

    final newRequest = SkillRequest(
      id: id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      kind: kind,
      status: RequestStatus.pending,
      urgency: urgency,
      requesterName: requesterName.trim().isEmpty ? AppConstants.defaultMemberName : requesterName.trim(),
      locationOrMode: locationOrMode.trim().isEmpty ? 'Online' : locationOrMode.trim(),
      preferredSchedule: preferredSchedule.trim().isEmpty ? 'Flexible' : preferredSchedule.trim(),
      createdAt: now,
      updatedAt: now,
      updates: [initialUpdate],
    );

    _requests = [newRequest, ..._requests];
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> claimRequest(String requestId, {String helperName = AppConstants.defaultMemberName}) async {
    final now = DateTime.now();
    _requests = _requests.map((req) {
      if (req.id != requestId) return req;
      final update = SkillUpdateEntry(
        id: 'upd-${now.microsecondsSinceEpoch}',
        requestId: req.id,
        requestTitle: req.title,
        authorName: helperName,
        message: 'Accepted & scheduled — coordinating session details.',
        timestamp: now,
        statusSnapshot: RequestStatus.accepted,
      );
      return req.copyWith(
        status: RequestStatus.accepted,
        helperName: helperName,
        updatedAt: now,
        updates: [update, ...req.updates],
      );
    }).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> rejectRequest(
    String requestId, {
    String authorName = AppConstants.defaultMemberName,
    String? reason,
  }) async {
    await postUpdate(
      requestId: requestId,
      message: (reason != null && reason.trim().isNotEmpty)
          ? 'Request declined: ${reason.trim()}'
          : 'Request declined.',
      authorName: authorName,
      newStatus: RequestStatus.rejected,
    );
  }

  Future<void> postUpdate({
    required String requestId,
    required String message,
    String authorName = AppConstants.defaultMemberName,
    RequestStatus? newStatus,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    _requests = _requests.map((req) {
      if (req.id != requestId) return req;
      final nextStatus = newStatus ?? req.status;
      final update = SkillUpdateEntry(
        id: 'upd-${now.microsecondsSinceEpoch}',
        requestId: req.id,
        requestTitle: req.title,
        authorName: authorName,
        message: trimmed,
        timestamp: now,
        statusSnapshot: nextStatus,
      );
      return req.copyWith(
        status: nextStatus,
        updatedAt: now,
        updates: [update, ...req.updates],
      );
    }).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> markCompleted(String requestId, {String authorName = AppConstants.defaultMemberName}) async {
    await postUpdate(
      requestId: requestId,
      message: 'Marked session as completed. Thank you!',
      authorName: authorName,
      newStatus: RequestStatus.completed,
    );
  }

  Future<void> markAllUpdatesRead() async {
    _requests = _requests
        .map(
          (req) => req.copyWith(
            updates: req.updates.map((u) => u.copyWith(isRead: true)).toList(),
          ),
        )
        .toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> resetDemoData() async {
    _requests = StorageService.seedRequests();
    clearFilters();
    await _storage.saveRequests(_requests);
  }
}
