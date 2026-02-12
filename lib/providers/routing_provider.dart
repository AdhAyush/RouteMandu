import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/database_helper.dart';
import '../services/raptor_router.dart';

/// Routing state enum for UI state management
enum RoutingState {
  idle,     // Initial state, waiting for user input
  loading,  // Loading data or computing routes
  loaded,   // Results available
  error     // Error occurred
}

/// Provider for managing routing state with ChangeNotifier
/// Handles initialization, stop selection, and route finding
class RoutingProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  RaptorRouter? _router;
  StaticTransitData? _transitData;

  // State
  RoutingState _state = RoutingState.idle;
  String _errorMessage = '';
  List<JourneyResult> _results = [];
  Stop? _sourceStop;
  Stop? _destStop;

  // Getters
  RoutingState get state => _state;
  String get errorMessage => _errorMessage;
  List<JourneyResult> get results => _results;
  Stop? get sourceStop => _sourceStop;
  Stop? get destStop => _destStop;
  bool get isInitialized => _router != null;

  /// Initialize the router by loading all transit data into RAM
  /// Should be called once at app startup
  Future<void> initialize() async {
    try {
      _state = RoutingState.loading;
      notifyListeners();

      // Load all static transit data into memory
      _transitData = await _dbHelper.getAllStaticData();

      // Create router with in-memory data
      _router = RaptorRouter(
        data: _transitData!,
        dbHelper: _dbHelper,
      );

      _state = RoutingState.idle;
      notifyListeners();
    } catch (e) {
      _state = RoutingState.error;
      _errorMessage = 'Failed to initialize transit data: $e';
      notifyListeners();
    }
  }

  /// Search stops by name for autocomplete
  /// Returns matching stops (case-insensitive partial match)
  Future<List<Stop>> searchStops(String query) async {
    if (query.trim().isEmpty) return [];
    return _dbHelper.searchStops(query);
  }

  /// Set the source (starting) stop
  void setSourceStop(Stop? stop) {
    _sourceStop = stop;
    // Clear results when selection changes
    if (_results.isNotEmpty) {
      _results = [];
      _state = RoutingState.idle;
    }
    notifyListeners();
  }

  /// Set the destination stop
  void setDestStop(Stop? stop) {
    _destStop = stop;
    // Clear results when selection changes
    if (_results.isNotEmpty) {
      _results = [];
      _state = RoutingState.idle;
    }
    notifyListeners();
  }

  /// Find routes between selected source and destination
  /// Runs the RAPTOR algorithm and updates state
  Future<void> findRoutes() async {
    // Validate inputs
    if (_router == null) {
      _state = RoutingState.error;
      _errorMessage = 'Transit data not initialized. Please restart the app.';
      notifyListeners();
      return;
    }

    if (_sourceStop == null || _destStop == null) {
      _state = RoutingState.error;
      _errorMessage = 'Please select both source and destination stops';
      notifyListeners();
      return;
    }

    if (_sourceStop!.id == _destStop!.id) {
      _state = RoutingState.error;
      _errorMessage = 'Source and destination cannot be the same stop';
      notifyListeners();
      return;
    }

    try {
      _state = RoutingState.loading;
      _results = [];
      _errorMessage = '';
      notifyListeners();

      // Run RAPTOR algorithm
      _results = await _router!.findRoutes(
        _sourceStop!.id,
        _destStop!.id,
      );

      // Update state based on results
      if (_results.isEmpty) {
        _state = RoutingState.error;
        _errorMessage = 'No routes found between ${_sourceStop!.name} '
            'and ${_destStop!.name}';
      } else {
        _state = RoutingState.loaded;
      }
      notifyListeners();
    } catch (e) {
      _state = RoutingState.error;
      _errorMessage = 'Error finding routes: $e';
      notifyListeners();
    }
  }

  /// Clear results and reset to idle state
  void clearResults() {
    _results = [];
    _state = RoutingState.idle;
    _errorMessage = '';
    notifyListeners();
  }

  /// Swap source and destination stops
  void swapStops() {
    final temp = _sourceStop;
    _sourceStop = _destStop;
    _destStop = temp;
    clearResults();
  }

  /// Reset all selections
  void reset() {
    _sourceStop = null;
    _destStop = null;
    clearResults();
  }
}