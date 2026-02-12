
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/models.dart';
import 'services/database_helper.dart';
import 'services/raptor_router.dart';
import 'providers/routing_provider.dart';
import 'screens/about_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'package:flutter/services.dart';
import 'screens/how_to_use_screen.dart';




void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // SystemChrome.setSystemUIOverlayStyle(
  //   SystemUiOverlayStyle(
  //     statusBarColor: Colors.transparent, // removes black bar
  //     statusBarIconBrightness: Brightness.dark, // icons visible on light bg
  //     statusBarBrightness: Brightness.light, // for iOS
  //   ),
  // );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );


  runApp(const KathmanduBusApp());
}

class KathmanduBusApp extends StatelessWidget {
  const KathmanduBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoutingProvider()..initialize(),
      child: MaterialApp(
        title: 'RouteMandu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E88E5),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();

    // Show splash for at least 3 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showSplash = false);
    });

    // Start provider initialization (if not already started)
    // final provider = context.read<RoutingProvider>();
    // if (!provider.isInitialized) {
    //   provider.initialize();
    // }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutingProvider>();

    // Show splash screen while the _showSplash flag is true
    if (_showSplash) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon/logo
              // Container(
              //   padding: const EdgeInsets.all(16), // optional padding around icon
              //   decoration: BoxDecoration(
              //     color: Colors.white,               // white background for icon
              //     borderRadius: BorderRadius.circular(24),
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.black.withOpacity(0.2),
              //         blurRadius: 20,
              //         offset: const Offset(0, 10),
              //       ),
              //     ],
              //   ),
              //   child: Image.asset(
              //     'assets/icon/app_icon.png',
              //     width: 120,          // max width
              //     height: 120,         // max height
              //     fit: BoxFit.contain, // preserves aspect ratio, no crop
              //   ),
              // ),
              // Icon
              Image.asset(
                'assets/icon/app_icon.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 32),
              const Text(
                'RouteMandu',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Offline Transit Navigation',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
              const SizedBox(height: 16),
              const Text(
                'Loading transit data...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // After splash, show home screen (even if provider is still loading)
    return const HomeScreen();
  }
}

/// Main screen with stop selection and route results
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _sourceController = TextEditingController();
  final _destController = TextEditingController();
  final _sourceFocusNode = FocusNode();
  final _destFocusNode = FocusNode();

  @override
  void dispose() {
    _sourceController.dispose();
    _destController.dispose();
    _sourceFocusNode.dispose();
    _destFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RouteMandu'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          // Add this actions list
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'about') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutScreen()),
                );
              } else if (value == 'howto') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HowToUseScreen()),
                );
              } else if (value == 'privacy') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'about',
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 12),
                    Text('About'),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'howto',
                child: Row(
                  children: [
                    Icon(Icons.help_outline),
                    SizedBox(width: 12),
                    Text('How to Use'),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'privacy',
                child: Row(
                  children: [
                    Icon(Icons.privacy_tip_outlined),
                    SizedBox(width: 12),
                    Text('Privacy Policy'),
                  ],
                ),
              ),

            ],
          ),
        ],
      ),
      body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: Column(
            children: [
              _buildSearchSection(context),
              Expanded(child: _buildResultsSection()),
            ],),)
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return Consumer<RoutingProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Source stop input with autocomplete
              StopAutocomplete(
                controller: _sourceController,
                focusNode: _sourceFocusNode,
                label: 'From (Source)',
                icon: Icons.trip_origin,
                iconColor: Colors.green,
                selectedStop: provider.sourceStop,
                onStopSelected: (stop) {
                  provider.setSourceStop(stop);
                  _sourceController.text = stop?.name ?? '';
                },
              ),
              const SizedBox(height: 8),
              // Swap button
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.swap_vert),
                  onPressed: () {
                    provider.swapStops();
                    _sourceController.text = provider.sourceStop?.name ?? '';
                    _destController.text = provider.destStop?.name ?? '';
                  },
                  tooltip: 'Swap source and destination',
                ),
              ),
              // Destination stop input with autocomplete
              StopAutocomplete(
                controller: _destController,
                focusNode: _destFocusNode,
                label: 'To (Destination)',
                icon: Icons.location_on,
                iconColor: Colors.red,
                selectedStop: provider.destStop,
                onStopSelected: (stop) {
                  provider.setDestStop(stop);
                  _destController.text = stop?.name ?? '';
                },
              ),
              const SizedBox(height: 16),
              // Find Routes button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: provider.sourceStop != null &&
                      provider.destStop != null &&
                      provider.state != RoutingState.loading
                      ? () => provider.findRoutes()
                      : null,
                  icon: const Icon(Icons.search),
                  label: const Text('Find Routes'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultsSection() {
    return Consumer<RoutingProvider>(
      builder: (context, provider, _) {
        switch (provider.state) {
          case RoutingState.loading:
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Finding best routes...'),
                ],
              ),
            );

          case RoutingState.error:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            );

          case RoutingState.loaded:

            final resultsToShow = provider.results.length > 5
            ? provider.results.sublist(0, 5)
            : provider.results;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: resultsToShow.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RouteCard(result: resultsToShow[index]),


                );
              },
            );

          case RoutingState.idle:
          default:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_bus,
                      size: 80,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select source and destination\nto find bus routes',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            );
        }
      },
    );
  }
}

/// Autocomplete input field for stop selection
class StopAutocomplete extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Stop? selectedStop;
  final ValueChanged<Stop?> onStopSelected;

  const StopAutocomplete({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.selectedStop,
    required this.onStopSelected,
  });

  @override
  State<StopAutocomplete> createState() => _StopAutocompleteState();
}

class _StopAutocompleteState extends State<StopAutocomplete> {
  List<Stop> _suggestions = [];
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChange() {
    if (!widget.focusNode.hasFocus) {
      // Delay removal to allow tap events to register
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _removeOverlay();
      });
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showOverlay() {
    _removeOverlay();
    if (_suggestions.isEmpty) return;

    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final stop = _suggestions[index];
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.location_on,
                      size: 20,
                      color: widget.iconColor.withOpacity(0.7),
                    ),
                    title: Text(stop.name),
                    onTap: () {
                      widget.onStopSelected(stop);
                      widget.controller.text = stop.name;
                      _removeOverlay();
                      widget.focusNode.unfocus();
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  Future<void> _onTextChanged(String query) async {
    // Clear selection if text doesn't match
    if (widget.selectedStop != null &&
        widget.selectedStop!.name != query) {
      widget.onStopSelected(null);
    }

    if (query.isEmpty) {
      _suggestions = [];
      _removeOverlay();
      return;
    }

    // Search for matching stops
    final provider = context.read<RoutingProvider>();
    _suggestions = await provider.searchStops(query);

    if (_suggestions.isNotEmpty && widget.focusNode.hasFocus) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        onChanged: _onTextChanged,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: Icon(widget.icon, color: widget.iconColor),
          suffixIcon: widget.selectedStop != null
              ? const Icon(Icons.check_circle, color: Colors.green)
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          hintText: 'Type to search stops...',
        ),
      ),
    );
  }
}



/// Card displaying a single route option - EXPANDABLE WITH DETAILS BELOW
class RouteCard extends StatefulWidget {
  final JourneyResult result;

  const RouteCard({super.key, required this.result});

  @override
  State<RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends State<RouteCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main card content (always visible)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Transfer badge and expand indicator
                  Row(
                    children: [
                      // Total Fare
                      // Column(
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   children: [
                      //     Text(
                      //       'Rs. ${result.totalFare}',
                      //       style: TextStyle(
                      //         fontSize: 24,
                      //         fontWeight: FontWeight.bold,
                      //         color: colorScheme.primary,
                      //       ),
                      //     ),
                      //     Text(
                      //       'Total Fare',
                      //       style: TextStyle(
                      //         fontSize: 12,
                      //         color: colorScheme.onSurface.withOpacity(0.6),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // const SizedBox(width: 24),
                      // // Estimated Time
                      // Column(
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   children: [
                      //     Text(
                      //       '${result.totalTime} min',
                      //       style: TextStyle(
                      //         fontSize: 24,
                      //         fontWeight: FontWeight.bold,
                      //         color: colorScheme.secondary,
                      //       ),
                      //     ),
                      //     Text(
                      //       'Est. Time',
                      //       style: TextStyle(
                      //         fontSize: 12,
                      //         color: colorScheme.onSurface.withOpacity(0.6),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // const Spacer(),
                      // // Transfer badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getBadgeColor(widget.result.transfers),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.result.transferLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            _isExpanded ? 'Less' : 'More',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isExpanded ? Icons.expand_less : Icons.expand_more,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Journey legs - COMPACT FORM (always visible)
                  ...widget.result.legs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final leg = entry.value;
                    final isLast = index == widget.result.legs.length - 1;

                    return JourneyLegItem(
                      leg: leg,
                      legNumber: index + 1,
                      showTransfer: !isLast,
                    );
                  }),
                ],
              ),
            ),

            // Expanded details section (shown below when tapped)
            if (_isExpanded) ...[
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant,  // ← Fully opaque
                  border: Border(
                    top: BorderSide(
                      color: colorScheme.outline.withOpacity(1),
                      width: 1,
                    ),
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.route,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Detailed Route',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Detailed stops for each leg
                    ...widget.result.legs.asMap().entries.map((entry) {
                      final index = entry.key;
                      final leg = entry.value;
                      final isLast = index == widget.result.legs.length - 1;

                      return JourneyLegDetails(
                        leg: leg,
                        legNumber: index + 1,
                        showDivider: !isLast,
                      );
                    }),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getBadgeColor(int transfers) {
    switch (transfers) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.orange;
      default:
        return Colors.red.shade400;
    }
  }
}

/// Single leg visualization - COMPACT FORM (original, unchanged)
class JourneyLegItem extends StatelessWidget {
  final JourneyLeg leg;
  final int legNumber;
  final bool showTransfer;

  const JourneyLegItem({
    super.key,
    required this.leg,
    required this.legNumber,
    required this.showTransfer,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    String formatRouteName(String routeName) {
      return routeName.contains(':')
          ? routeName.split(':').last.trim()
          : routeName.trim();
    }


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bus info row
        Row(
          children: [
            // Leg number badge
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$legNumber',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Route and company name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    leg.companyName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    leg.routeName.contains(':')
                        ? leg.routeName.split(':').last.trim()
                        : leg.routeName.trim()
                    ,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            // Leg fare
            // Text(
            //   'Rs. ${leg.fare}',
            //   style: TextStyle(
            //     fontWeight: FontWeight.w500,
            //     color: colorScheme.primary,
            //   ),
            // ),
          ],
        ),
        // Route visualization (from -> to)
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Visual timeline
              Column(
                children: [
                  const SizedBox(height: 8),
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: colorScheme.primary,
                  ),
                  Container(
                    width: 2,
                    height: 30,
                    color: colorScheme.primary.withOpacity(0.3),
                  ),
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Stop names
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      leg.fromStopName,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      leg.toStopName,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),


              // Leg time
              // Text(
              //   '~${leg.estimatedTime} min',
              //   style: TextStyle(
              //     fontSize: 12,
              //     color: colorScheme.onSurface.withOpacity(0.6),
              //   ),
              // ),
            ],
          ),
        ),
        // Transfer indicator
        if (showTransfer) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 8 ,top: 8, bottom: 8),
            child: Row(
              children: [
                Icon(
                  Icons.transfer_within_a_station,
                  size: 20,
                  color: colorScheme.tertiary,
                ),
                const SizedBox(width: 8),
                // Text(
                //   'Switch at ${leg.toStopName}',
                //   style: TextStyle(
                //     fontSize: 12,
                //     fontStyle: FontStyle.italic,
                //     color: colorScheme.tertiary,
                //   ),
                // ),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Switch at ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: leg.toStopName,
                        style: const TextStyle(fontWeight: FontWeight.bold),

                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: colorScheme.tertiary,
                  ),
                ),


              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Detailed stops display (shown in expanded section)
class JourneyLegDetails extends StatelessWidget {
  final JourneyLeg leg;
  final int legNumber;
  final bool showDivider;

  const JourneyLegDetails({
    super.key,
    required this.leg,
    required this.legNumber,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Leg header
        Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$legNumber',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${leg.companyName}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Horizontal scrollable stops
        FutureBuilder<List<Stop>>(
          future: _loadStopPath(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Loading stops...',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              );
            }

            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '${leg.fromStopName} → ${leg.toStopName}',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              );
            }

            final stops = snapshot.data!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stop count
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${stops.length} stops',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.primary.withOpacity(0.7),
                    ),
                  ),
                ),

                // Horizontal scrollable stops
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: stops.length,
                    itemBuilder: (context, index) {
                      final stop = stops[index];
                      final isFirst = index == 0;
                      final isLast = index == stops.length - 1;

                      return Row(
                        children: [
                          // Stop item
                          Container(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isFirst
                                      ? Icons.circle
                                      : (isLast ? Icons.location_on : Icons.circle_outlined),
                                  size: isFirst || isLast ? 12 : 8,
                                  color: isFirst || isLast
                                      ? colorScheme.primary
                                      : colorScheme.primary.withOpacity(0.5),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  stop.name,
                                  style: TextStyle(
                                    fontSize: isFirst || isLast ? 10 : 9,
                                    fontWeight: isFirst || isLast
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isFirst || isLast
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          // Connector line
                          if (!isLast)
                            Container(
                              width: 16,
                              height: 2,
                              margin: const EdgeInsets.only(bottom: 30),
                              color: colorScheme.primary.withOpacity(0.3),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),

        // Divider between legs
        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              color: colorScheme.outline.withOpacity(0.3),
              height: 1,
            ),
          ),
      ],
    );
  }

  Future<List<Stop>> _loadStopPath() async {
    final dbHelper = DatabaseHelper();
    return await dbHelper.getRouteStopsBetween(
      leg.routeId,
      leg.fromStopId,
      leg.toStopId,
    );
  }
}
