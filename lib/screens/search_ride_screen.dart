import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/services/ride_service.dart';
import 'package:smart_commute/utils/debouncer.dart';
import 'package:smart_commute/widgets/notification_badge_icon.dart';
import 'package:smart_commute/widgets/search_form.dart';
import 'package:smart_commute/widgets/recent_searches.dart';
import 'package:smart_commute/widgets/ride_tile.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
import 'package:smart_commute/utils/simple_label_style.dart';
import 'package:smart_commute/utils/validators.dart';
import 'package:smart_commute/widgets/app_drawer.dart';

class SearchRideScreen extends StatefulWidget {
  static const String id = 'search_ride_screen';
  const SearchRideScreen({super.key});

  @override
  State<SearchRideScreen> createState() => _SearchRideScreenState();
}

class _SearchRideScreenState extends State<SearchRideScreen> {
  final TextEditingController _leavingFromController = TextEditingController();
  final TextEditingController _goingToController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final RideService _rideService = RideService();
  static const EdgeInsets _sectionInset = EdgeInsets.only(left: 14.0);

final _debouncer = Debouncer(delay: const Duration(milliseconds: 500));

  List<RideModel> _searchResults = [];
  bool _isSearching = false;
  bool _hasSearched = false;
  // driverName is now stored on RideModel (denormalized)

  // Search history
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
  }

  Future<void> _loadSearchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('search_history') ?? [];
      setState(() {
        _recentSearches = list;
      });
    } catch (_) {
      setState(() {
        _recentSearches = [];
      });
    }
  }

  // Save a new search to history
  Future<void> _saveToSearchHistory(String origin, String destination) async {
    final searchEntry = '$origin -> $destination';

    setState(() {
      _recentSearches.removeWhere((item) => item == searchEntry);
      _recentSearches.insert(0, searchEntry);
      if (_recentSearches.length > 3) {
        _recentSearches = _recentSearches.take(3).toList();
      }
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('search_history', _recentSearches);
    } catch (_) {
      // ignore persistence errors
    }
  }

  // When user taps a recent search chip
  Future<void> _onRecentSearchTap(String searchEntry) async {
    // Parse "Origin -> Destination" format
    final parts = searchEntry.split(' -> ');

    if (parts.length == 2) {
      final origin = parts[0].trim();
      final destination = parts[1].trim();

      // Fill the input fields
      setState(() {
        _leavingFromController.text = origin;
        _goingToController.text = destination;
      });

      // Perform search automatically
      await _onSearchPressed();
    }
  }

  // Check if this is a returning user (has search history)
  bool _isReturningUser() {
    return _recentSearches.isNotEmpty;
  }

  Widget _buildAvailableRideTile(RideModel ride) {
    return RideTile(ride: ride);
  }

  @override
  void dispose() {
    _leavingFromController.dispose();
    _goingToController.dispose();
    _debouncer.dispose();
    super.dispose();
  }


  void _onFieldsChanged() {
    final origin = _leavingFromController.text.trim();
    final destination = _goingToController.text.trim();

    if (origin.isEmpty || destination.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }

    _debouncer.run(() {
      _executeSearchQuery(origin, destination, saveHistory: false);
    });
  }

  Future<void> _executeSearchQuery(String origin, String destination, {required bool saveHistory}) async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    if (saveHistory) {
      _saveToSearchHistory(origin, destination);
    }

    try {

      final results = await _rideService.searchAvailableRides(
        origin: origin,
        destination: destination,
      );

      if (!mounted) return;

      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      setState(() {
        _searchResults = results.where((ride) => ride.driverId != currentUserId).toList();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchResults = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Widget _guideItem(IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textDarkMuted, fontSize: 13),
      ),
    );
  }

  Future<void> _onSearchPressed() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final origin = _leavingFromController.text.trim();
    final destination = _goingToController.text.trim();
   await _executeSearchQuery(origin, destination, saveHistory: true);
    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    _saveToSearchHistory(origin, destination);

    try {
      final results = await _rideService.searchAvailableRides(
        origin: origin,
        destination: destination,
      );

      if (!mounted) return;

      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      setState(() {
        _searchResults = results.where((ride) => ride.driverId != currentUserId).toList();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchResults = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Find a Ride",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
       actions: [
        
        
        const NotificationBadgeIcon(iconColor: Colors.white),
        const SizedBox(width: 10), // Clean spacing padding
      
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchForm(
                leavingFromController: _leavingFromController,
                goingToController: _goingToController,
                formKey: _formKey,
                isSearching: _isSearching,
                onSearch: _onSearchPressed,
                leavingValidator: Validators.validateLocation,
                goingValidator: Validators.validateLocation,
                onFieldsChanged: _onFieldsChanged,
              ),
              const SizedBox(height: 20),
              if (_isSearching)
                const AppLoader(padding: EdgeInsets.symmetric(vertical: 12))
              else if (_hasSearched && _searchResults.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No upcoming rides found for this route.'),
                  ),
                )
              else if (_searchResults.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isReturningUser())
                      Padding(
                        padding: const EdgeInsets.only(left: 14.0, bottom: 20),
                        child: RecentSearches(
                          items: _recentSearches,
                          onTap: _onRecentSearchTap,
                        ),
                      ),
                    Padding(
                      padding: _sectionInset,
                      child: Text(
                        'AVAILABLE RIDES (${_searchResults.length})',
                        style: simpleLabelStyle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        return _buildAvailableRideTile(_searchResults[index]);
                      },
                    ),
                  ],
                )
              else
                // Show recent searches if returning user, otherwise show guide
                _isReturningUser()
                    ? RecentSearches(
                        items: _recentSearches,
                        onTap: _onRecentSearchTap,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "HOW TO FIND A RIDE",
                            style: simpleLabelStyle,
                          ),
                          const SizedBox(height: 16),
                          _guideItem(
                            Icons.search,
                            "Search",
                            "Enter your pickup and destination points.",
                          ),
                          _guideItem(
                            Icons.event_available,
                            "Choose",
                            "Pick a ride that matches your timings.",
                          ),
                          _guideItem(
                            Icons.check_circle_outline,
                            "Book",
                            "Confirm your seat and chat with the driver.",
                          ),
                        ],
                      ),
            ],
          ),
        ),
      ),
    );
  }
}
