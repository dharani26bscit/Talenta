import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/skill_request.dart';
import '../services/storage_service.dart';

/// Central state container for Talenta skill-sharing requests and updates.
class TalentaProvider extends ChangeNotifier {
  TalentaProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<SkillRequest> _requests = StorageService.seedRequests();
  final List<CommunityMember> _members = StorageService.seedMembers();
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  String _searchQuery = '';
  RequestStatus? _statusFilter;
  SkillCategory? _categoryFilter;

  List<SkillRequest> get allRequests => List.unmodifiable(_requests);
  List<CommunityMember> get members => List.unmodifiable(_members);
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;
  String get searchQuery => _searchQuery;
  RequestStatus? get statusFilter => _statusFilter;
  SkillCategory? get categoryFilter => _categoryFilter;

  int get openCount => _requests.where((r) => r.status == RequestStatus.open).length;
  int get inProgressCount => _requests.where((r) => r.status == RequestStatus.inProgress).length;
  int get completedCount => _requests.where((r) => r.status == RequestStatus.completed).length;
  int get urgentOpenCount => _requests
      .where((r) => r.status == RequestStatus.open && r.urgency == RequestUrgency.urgent)
      .length;

  /// All updates flattened newest-first across all skill-sharing threads.
  List<SkillUpdateEntry> get allUpdates {
    final entries = _requests.expand((r) => r.updates).toList();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  int get unreadUpdateCount => allUpdates.where((u) => !u.isRead).length;

  List<SkillRequest> get filteredRequests {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _requests.where((req) {
      if (_statusFilter != null && req.status != _statusFilter) {
        return false;
      }
      if (_categoryFilter != null && req.category != _categoryFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = '${req.title} ${req.description} ${req.requesterName} ${req.locationOrMode} ${req.category.label}'
            .toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  List<SkillRequest> get priorityRequests {
    final active = _requests.where((r) => r.status != RequestStatus.completed).toList();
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
    _isLoaded = true;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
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
      statusSnapshot: RequestStatus.open,
    );

    final newRequest = SkillRequest(
      id: id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      kind: kind,
      status: RequestStatus.open,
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
        statusSnapshot: RequestStatus.inProgress,
      );
      return req.copyWith(
        status: RequestStatus.inProgress,
        helperName: helperName,
        updatedAt: now,
        updates: [update, ...req.updates],
      );
    }).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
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
