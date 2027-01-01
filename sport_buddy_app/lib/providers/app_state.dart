import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sport_repository.dart';
import '../models/models.dart';
import '../utils/error_messages.dart';

class AppState extends ChangeNotifier {
  AppState(this._repo);

  final SportRepository _repo;
  static const String _kThemeMode = 'sb_theme_mode';

  bool _initializing = true;
  bool _busy = false;
  String? _errorMessage;
  String? _noticeMessage;

  ThemeMode _themeMode = ThemeMode.system;
  AppUser? _currentUser;

  List<SportCategory> _sports = [];
  List<VenuePreset> _venues = [];
  List<SportActivity> _activities = [];
  List<AppUser> _teammates = [];
  List<ActivityPhoto> _photos = [];

  final Map<int, List<ActivityComment>> _commentsByActivity = {};
  final Set<int> _loadingCommentIds = {};
  StreamSubscription<void>? _authSub;

  int? _selectedSportId;
  String _activityQuery = '';
  bool _showPastGames = false;
  int _selectedNavIndex = 0;
  int _favUpdateSeq = 0;
  bool _disposed = false;

  bool get isLive => _repo.isLive;
  bool get initializing => _initializing;
  bool get busy => _busy;
  String? get errorMessage => _errorMessage;
  String? get noticeMessage => _noticeMessage;
  ThemeMode get themeMode => _themeMode;
  bool get showPastGames => _showPastGames;

  bool get isDarkMode {
    if (_themeMode == ThemeMode.dark) return true;
    if (_themeMode == ThemeMode.light) return false;
    return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
  }

  bool isLoadingComments(int activityId) =>
      _loadingCommentIds.contains(activityId);

  void _clearSessionState() {
    _currentUser = null;
    _activities = [];
    _teammates = [];
    _photos = [];
    _commentsByActivity.clear();
    _loadingCommentIds.clear();
    _selectedSportId = null;
    _activityQuery = '';
    _showPastGames = false;
    _selectedNavIndex = 0;
    _errorMessage = null;
    _busy = false;
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    super.dispose();
  }

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  List<SportCategory> get sports => _sports;
  List<VenuePreset> get venues => _venues;
  List<SportActivity> get activities => _activities;

  List<VenuePreset> venuesForSport(int? sportId) {
    if (sportId == null) return _venues;
    final matching = _venues.where((v) => v.sportId == sportId).toList();
    return matching.isNotEmpty ? matching : _venues;
  }

  VenuePreset? matchVenue(String location) {
    final lower = location.trim().toLowerCase();
    if (lower.isEmpty) return null;
    for (final v in _venues) {
      if (lower.contains(v.name.toLowerCase())) return v;
    }
    return null;
  }
  List<AppUser> get teammates => _teammates;
  List<ActivityPhoto> get photos => _photos;

  int? get selectedSportId => _selectedSportId;
  String get activityQuery => _activityQuery;
  int get selectedNavIndex => _selectedNavIndex;

  SportCategory? sportById(int? id) {
    if (id == null) return null;
    for (final sport in _sports) {
      if (sport.id == id) return sport;
    }
    return null;
  }

  bool _isVisibleInUpcomingHome(SportActivity a) {
    if (a.isUpcoming) return true;
    final isMine = _currentUser != null && a.createdBy == _currentUser!.id;
    return isMine && (a.isPending || a.isRejected) && !a.isPast;
  }

  int get upcomingGamesCount =>
      _activities.where(_isVisibleInUpcomingHome).length;

  int get pastGamesCount =>
      _activities.where((a) => !_isVisibleInUpcomingHome(a)).length;

  List<SportActivity> get filteredActivities {
    final q = _activityQuery.trim().toLowerCase();
    final list = _activities.where((a) {
      final matchesSport =
          _selectedSportId == null || a.sportId == _selectedSportId;
      if (!matchesSport) return false;
      final inUpcoming = _isVisibleInUpcomingHome(a);
      if (!_showPastGames && !inUpcoming) return false;
      if (_showPastGames && inUpcoming) return false;
      if (q.isEmpty) return true;
      final sportName = sportById(a.sportId)?.name.toLowerCase() ?? '';
      return a.title.toLowerCase().contains(q) ||
          a.location.toLowerCase().contains(q) ||
          sportName.contains(q);
    }).toList();

    final favs = _currentUser?.favouriteSportIds ?? const [];
    list.sort((a, b) {
      final aFav = favs.contains(a.sportId);
      final bFav = favs.contains(b.sportId);
      if (aFav != bFav) return aFav ? -1 : 1;
      return _showPastGames
          ? b.startsAt.compareTo(a.startsAt)
          : a.startsAt.compareTo(b.startsAt);
    });
    return list;
  }

  List<SportActivity> get myHostedActivities => _currentUser == null
      ? const []
      : _activities.where((a) => a.createdBy == _currentUser!.id).toList();

  List<SportActivity> get myJoinedActivities =>
      _activities.where((a) => a.isJoinedByMe).toList();

  List<ActivityComment> commentsFor(int activityId) =>
      _commentsByActivity[activityId] ?? const [];

  Future<void> initialize() async {
    _initializing = true;
    _safeNotify();
    _authSub?.cancel();
    _authSub = _repo.onAuthSignedOut.listen((_) {
      if (_currentUser != null) {
        _clearSessionState();
        _noticeMessage = 'Your session has ended. Please sign in again.';
        _safeNotify();
      }
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_kThemeMode);
      if (savedTheme == 'dark') _themeMode = ThemeMode.dark;
      if (savedTheme == 'light') _themeMode = ThemeMode.light;

      _sports = await _repo.fetchSports();
      _venues = await _repo.fetchVenues();
      _currentUser = await _repo.restoreSession();
      if (_currentUser != null) {
        await refreshAll();
      }
    } catch (e) {
      _errorMessage = formatUserError(e);
    } finally {
      _initializing = false;
      _safeNotify();
    }
  }

  Future<void> refreshAll() async {
    _errorMessage = null;
    try {
      _sports = await _repo.fetchSports();
      _venues = await _repo.fetchVenues();
      _activities = await _repo.fetchActivities(
        currentUserId: _currentUser?.id,
      );
      if (_currentUser != null) {
        _teammates = await _repo.fetchTeammates(
          currentUserId: _currentUser!.id,
        );
      } else {
        _teammates = [];
      }
      _photos = await _repo.fetchPhotoFeed(currentUserId: _currentUser?.id);
    } catch (e) {
      _errorMessage = formatUserError(e);
    }
    _safeNotify();
  }

  Future<void> toggleThemeMode() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    _safeNotify();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kThemeMode,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index.clamp(0, 3);
    _safeNotify();
  }

  void selectSportFilter(int? sportId) {
    _selectedSportId = _selectedSportId == sportId ? null : sportId;
    _safeNotify();
  }

  void setActivityQuery(String query) {
    _activityQuery = query;
    _safeNotify();
  }

  void setShowPastGames(bool value) {
    _showPastGames = value;
    _safeNotify();
  }

  void clearError() {
    _errorMessage = null;
    _safeNotify();
  }

  void clearNotice() {
    _noticeMessage = null;
    _safeNotify();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _noticeMessage = null;
    return _runBusy(() async {
      _currentUser = await _repo.signIn(email: email, password: password);
      _selectedNavIndex = 0;
      await refreshAll();
    });
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String location,
    required String skillLevel,
    required List<int> favouriteSportIds,
  }) async {
    if (_busy) return false;
    _busy = true;
    _errorMessage = null;
    _noticeMessage = null;
    _safeNotify();
    try {
      _currentUser = await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
        location: location,
        skillLevel: skillLevel,
        favouriteSportIds: favouriteSportIds,
      );
      _selectedNavIndex = 0;
      await refreshAll();
      return true;
    } on EmailConfirmationRequiredException catch (e) {
      _currentUser = null;
      _noticeMessage = e.toString();
      return false;
    } catch (e) {
      _errorMessage = formatUserError(e);
      return false;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  Future<void> signOut() async {
    try {
      await _repo.signOut();
    } finally {
      _clearSessionState();
      _noticeMessage = null;
      _safeNotify();
    }
  }

  Future<bool> updateProfile(AppUser updated) async {
    return _runBusy(() async {
      _currentUser = await _repo.updateProfile(updated);
      _safeNotify();
    });
  }

  Future<bool> toggleFavouriteSport(int sportId) async {
    final user = _currentUser;
    if (user == null) return false;
    final seq = ++_favUpdateSeq;
    final next = List<int>.from(user.favouriteSportIds);
    if (next.contains(sportId)) {
      next.remove(sportId);
    } else {
      next.add(sportId);
    }
    final optimistic = user.copyWith(favouriteSportIds: next);
    _currentUser = optimistic;
    _safeNotify();
    try {
      final saved = await _repo.updateProfile(optimistic);
      if (seq == _favUpdateSeq) {
        _currentUser = saved;
        _safeNotify();
      }
      return true;
    } catch (e) {
      if (seq == _favUpdateSeq) {
        _errorMessage = formatUserError(e);
        _currentUser = user;
        _safeNotify();
      }
      return false;
    }
  }

  Future<bool> createActivity({
    required String title,
    required int sportId,
    required String location,
    required DateTime startsAt,
    required int maxPlayers,
    required String description,
    double? latitude,
    double? longitude,
  }) async {
    final host = _currentUser;
    if (host == null) return false;
    return _runBusy(() async {
      await _repo.createActivity(
        host: host,
        title: title,
        sportId: sportId,
        location: location,
        startsAt: startsAt,
        maxPlayers: maxPlayers,
        description: description,
        latitude: latitude,
        longitude: longitude,
      );
      await refreshAll();
    });
  }

  Future<bool> toggleJoinActivity(SportActivity activity) async {
    final user = _currentUser;
    if (user == null) return false;
    return _runBusy(() async {
      if (activity.isJoinedByMe) {
        await _repo.leaveActivity(activityId: activity.id, userId: user.id);
      } else {
        await _repo.joinActivity(activityId: activity.id, userId: user.id);
      }
      _activities = await _repo.fetchActivities(currentUserId: user.id);
    });
  }

  Future<bool> cancelActivity(SportActivity activity) async {
    final user = _currentUser;
    if (user == null) return false;
    return _runBusy(() async {
      await _repo.cancelActivity(activityId: activity.id, userId: user.id);
      _activities = await _repo.fetchActivities(currentUserId: user.id);
    });
  }

  Future<void> loadComments(int activityId) async {
    _loadingCommentIds.add(activityId);
    _safeNotify();
    try {
      _commentsByActivity[activityId] = await _repo.fetchComments(activityId);
    } catch (e) {
      _errorMessage = formatUserError(e);
    } finally {
      _loadingCommentIds.remove(activityId);
      _safeNotify();
    }
  }

  Future<bool> postComment(int activityId, String body) async {
    final author = _currentUser;
    if (author == null || body.trim().isEmpty) return false;
    try {
      final comment = await _repo.addComment(
        activityId: activityId,
        author: author,
        body: body,
      );
      final list = List<ActivityComment>.from(commentsFor(activityId))
        ..add(comment);
      _commentsByActivity[activityId] = list;
      _safeNotify();
      return true;
    } catch (e) {
      _errorMessage = formatUserError(e);
      _safeNotify();
      return false;
    }
  }

  Future<bool> uploadPhoto({
    required int activityId,
    required String activityTitle,
    required int sportId,
    required String caption,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final uploader = _currentUser;
    if (uploader == null) return false;
    return _runBusy(() async {
      final photo = await _repo.submitPhoto(
        uploader: uploader,
        activityId: activityId,
        activityTitle: activityTitle,
        sportId: sportId,
        caption: caption,
        bytes: bytes,
        fileName: fileName,
      );
      _photos = [photo, ..._photos];
    });
  }

  Future<void> resetDemoData() async {
    if (isLive) return;
    await _repo.resetDemoData();
    _clearSessionState();
    _noticeMessage = null;
    _sports = await _repo.fetchSports();
    _venues = await _repo.fetchVenues();
    _safeNotify();
  }

  Future<bool> _runBusy(Future<void> Function() action) async {
    if (_busy) return false;
    _busy = true;
    _errorMessage = null;
    _safeNotify();
    try {
      await action();
      return true;
    } catch (e) {
      _errorMessage = formatUserError(e);
      return false;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }
}
