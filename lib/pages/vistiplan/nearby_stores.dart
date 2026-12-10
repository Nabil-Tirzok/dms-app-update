import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/pages/vistiplan/in_visit.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as native_geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart' as geo;
import 'package:url_launcher/url_launcher.dart';

final approvedNearbyVisitsProvider = FutureProvider.autoDispose<List<Visit>>((
  ref,
) async {
  final auth = ref.watch(authProvider);
  final repo = ref.read(visitRepositoryProvider);

  final response = await repo.fetchVisitList(
    token: auth.token,
    visitDate: DateTime.now(),
    status: VisitStatus.approved.value,
    limit: 100,
  );

  return response.items
      .where(
        (visit) =>
            visit.status == VisitStatus.approved &&
            visit.visitTargetType == VisitTargetType.partner &&
            visit.partnerInfo != null,
      )
      .toList();
});

class StoreLocationText extends StatefulWidget {
  final double? latitude;
  final double? longitude;

  const StoreLocationText({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  static final Map<String, String> _cache = {};

  static String? cachedValue(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return null;
    return _cache[_coordinateKey(latitude, longitude)];
  }

  static String _coordinateKey(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
  }

  @override
  State<StoreLocationText> createState() => _StoreLocationTextState();
}

class _StoreLocationTextState extends State<StoreLocationText> {
  String? _location;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  @override
  void didUpdateWidget(covariant StoreLocationText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude) {
      _loadLocation();
    }
  }

  Future<void> _loadLocation() async {
    final latitude = widget.latitude;
    final longitude = widget.longitude;
    if (latitude == null || longitude == null) {
      if (mounted) setState(() => _location = 'Location unavailable');
      return;
    }

    final key = StoreLocationText._coordinateKey(latitude, longitude);
    final cached = StoreLocationText._cache[key];
    if (cached != null) {
      if (mounted) setState(() => _location = cached);
      return;
    }

    if (mounted) setState(() => _loading = true);

    try {
      final response = await Dio().get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'format': 'jsonv2',
          'addressdetails': 1,
          'zoom': 18,
        },
        options: Options(
          headers: {
            'User-Agent': 'DMS-Cement-Mobile-App',
            'Accept': 'application/json',
          },
        ),
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid OpenStreetMap response');
      }

      final address = data['address'];
      final parts = <String>[];
      if (address is Map) {
        for (final field in [
          'road',
          'pedestrian',
          'neighbourhood',
          'suburb',
          'village',
          'town',
          'city',
          'city_district',
          'county',
        ]) {
          final value = address[field];
          if (value is String && value.trim().isNotEmpty) {
            final trimmed = value.trim();
            if (!parts.contains(trimmed)) parts.add(trimmed);
          }
          if (parts.length == 2) break;
        }
      }

      final displayName = data['display_name'];
      if (parts.isEmpty &&
          displayName is String &&
          displayName.trim().isNotEmpty) {
        parts.addAll(
          displayName
              .split(',')
              .map((part) => part.trim())
              .where((part) => part.isNotEmpty)
              .take(2),
        );
      }

      final result = parts.isEmpty
          ? '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}'
          : parts.join(', ');

      StoreLocationText._cache[key] = result;
      if (mounted) setState(() => _location = result);
    } catch (_) {
      final result =
          '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
      StoreLocationText._cache[key] = result;
      if (mounted) setState(() => _location = result);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value =
        _location ??
        (_loading ? 'Loading location...' : 'Location unavailable');

    return Text(
      value,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}

class StoreRouteInfo {
  final double distanceKm;
  final int durationMinutes;

  const StoreRouteInfo({
    required this.distanceKm,
    required this.durationMinutes,
  });
}

class StoreRouteBox extends StatefulWidget {
  final double? currentLatitude;
  final double? currentLongitude;
  final double? storeLatitude;
  final double? storeLongitude;
  final double? straightDistanceKm;

  const StoreRouteBox({
    super.key,
    required this.currentLatitude,
    required this.currentLongitude,
    required this.storeLatitude,
    required this.storeLongitude,
    required this.straightDistanceKm,
  });

  static final Map<String, StoreRouteInfo> _cache = {};

  static String _key(
    double currentLatitude,
    double currentLongitude,
    double storeLatitude,
    double storeLongitude,
  ) {
    return '${currentLatitude.toStringAsFixed(5)},'
        '${currentLongitude.toStringAsFixed(5)}>'
        '${storeLatitude.toStringAsFixed(5)},'
        '${storeLongitude.toStringAsFixed(5)}';
  }

  static Future<Map<String, StoreRouteInfo>> fetchRoutesForStores({
    required double? currentLatitude,
    required double? currentLongitude,
    required List<PartnerDetailedInfo> stores,
  }) async {
    if (currentLatitude == null || currentLongitude == null) {
      return const {};
    }

    final storesWithCoordinates = stores
        .where((store) => store.latitude != null && store.longitude != null)
        .toList();
    final results = <String, StoreRouteInfo>{};
    final uncachedStores = <PartnerDetailedInfo>[];

    for (final store in storesWithCoordinates) {
      final key = _key(
        currentLatitude,
        currentLongitude,
        store.latitude!,
        store.longitude!,
      );
      final cached = _cache[key];
      if (cached == null) {
        uncachedStores.add(store);
      } else {
        results[key] = cached;
      }
    }

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 12),
      ),
    );

    for (var start = 0; start < uncachedStores.length; start += 40) {
      final chunk = uncachedStores.skip(start).take(40).toList();
      final coordinates = [
        '$currentLongitude,$currentLatitude',
        for (final store in chunk) '${store.longitude},${store.latitude}',
      ];

      try {
        final response = await dio.get(
          'https://router.project-osrm.org/table/v1/driving/'
          '${coordinates.join(';')}',
          queryParameters: {
            'sources': '0',
            'destinations': List.generate(
              chunk.length,
              (index) => '${index + 1}',
            ).join(';'),
            'annotations': 'distance,duration',
          },
          options: Options(headers: {'Accept': 'application/json'}),
        );

        final data = response.data;
        if (data is! Map<String, dynamic> || data['code'] != 'Ok') {
          continue;
        }

        final distanceRows = data['distances'];
        final durationRows = data['durations'];
        if (distanceRows is! List ||
            distanceRows.isEmpty ||
            distanceRows.first is! List ||
            durationRows is! List ||
            durationRows.isEmpty ||
            durationRows.first is! List) {
          continue;
        }

        final distances = distanceRows.first as List;
        final durations = durationRows.first as List;
        for (var index = 0; index < chunk.length; index++) {
          if (index >= distances.length || index >= durations.length) continue;

          final distance = (distances[index] as num?)?.toDouble();
          final duration = (durations[index] as num?)?.toDouble();
          if (distance == null || duration == null) continue;

          final store = chunk[index];
          final key = _key(
            currentLatitude,
            currentLongitude,
            store.latitude!,
            store.longitude!,
          );
          final route = StoreRouteInfo(
            distanceKm: distance / 1000,
            durationMinutes: (duration / 60).ceil() < 1
                ? 1
                : (duration / 60).ceil(),
          );
          _cache[key] = route;
          results[key] = route;
        }
      } catch (_) {
        // Keep straight-line distance and ETA as a visible fallback.
      }
    }

    return results;
  }

  @override
  State<StoreRouteBox> createState() => _StoreRouteBoxState();
}

class _StoreRouteBoxState extends State<StoreRouteBox> {
  StoreRouteInfo? _route;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  @override
  void didUpdateWidget(covariant StoreRouteBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLatitude != widget.currentLatitude ||
        oldWidget.currentLongitude != widget.currentLongitude ||
        oldWidget.storeLatitude != widget.storeLatitude ||
        oldWidget.storeLongitude != widget.storeLongitude) {
      _loadRoute();
    }
  }

  Future<void> _loadRoute() async {
    final currentLatitude = widget.currentLatitude;
    final currentLongitude = widget.currentLongitude;
    final storeLatitude = widget.storeLatitude;
    final storeLongitude = widget.storeLongitude;

    if (currentLatitude == null ||
        currentLongitude == null ||
        storeLatitude == null ||
        storeLongitude == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    final key = StoreRouteBox._key(
      currentLatitude,
      currentLongitude,
      storeLatitude,
      storeLongitude,
    );
    final cached = StoreRouteBox._cache[key];
    if (cached != null) {
      if (mounted) {
        setState(() {
          _route = cached;
          _loading = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _loading = true);

    try {
      final response = await Dio().get(
        'https://router.project-osrm.org/route/v1/driving/'
        '$currentLongitude,$currentLatitude;'
        '$storeLongitude,$storeLatitude',
        queryParameters: {
          'overview': 'false',
          'alternatives': 'false',
          'steps': 'false',
        },
        options: Options(headers: {'Accept': 'application/json'}),
      );

      final data = response.data;
      if (data is! Map<String, dynamic> || data['code'] != 'Ok') {
        throw const FormatException('OSRM route unavailable');
      }

      final routes = data['routes'];
      if (routes is! List || routes.isEmpty) {
        throw const FormatException('OSRM route unavailable');
      }

      final route = routes.first;
      if (route is! Map) {
        throw const FormatException('Invalid OSRM route');
      }

      final distance = (route['distance'] as num?)?.toDouble();
      final duration = (route['duration'] as num?)?.toDouble();
      if (distance == null || duration == null) {
        throw const FormatException('Invalid OSRM route values');
      }

      final result = StoreRouteInfo(
        distanceKm: distance / 1000,
        durationMinutes: (duration / 60).ceil() < 1
            ? 1
            : (duration / 60).ceil(),
      );

      StoreRouteBox._cache[key] = result;
      if (mounted) {
        setState(() {
          _route = result;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final distanceKm = _route?.distanceKm ?? widget.straightDistanceKm;
    final durationMinutes = _route?.durationMinutes;
    final fallbackMinutes = widget.straightDistanceKm == null
        ? null
        : (widget.straightDistanceKm! * 2).ceil();

    final distance = distanceKm == null
        ? '—'
        : '${distanceKm.toStringAsFixed(distanceKm < 10 ? 1 : 0)} km';
    final eta = durationMinutes == null
        ? fallbackMinutes == null
              ? 'ETA —'
              : '≈$fallbackMinutes min'
        : '≈$durationMinutes min';

    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(Icons.near_me, size: 15, color: colors.onSecondaryContainer),
          const SizedBox(height: 2),
          if (_loading)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: colors.onSecondaryContainer,
              ),
            )
          else
            Text(
              distance,
              style: TextStyle(
                color: colors.onSecondaryContainer,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          Text(
            eta,
            style: TextStyle(color: colors.onSecondaryContainer, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class NearbyStoresPage extends ConsumerStatefulWidget {
  const NearbyStoresPage({super.key});

  @override
  ConsumerState<NearbyStoresPage> createState() => _NearbyStoresPageState();
}

class _NearbyStoresPageState extends ConsumerState<NearbyStoresPage> {
  final TextEditingController _searchController = TextEditingController();
  final LocationService _locationService = LocationService();

  Position? _position;
  String? _locationName;
  DateTime? _locationUpdatedAt;
  int _locationRequestId = 0;

  bool _isRefreshingLocation = true;
  bool _showFilters = true;
  bool _showMap = false;

  String _searchQuery = '';
  String _storeFilter = 'All';
  String _territory = 'All';
  String _area = 'All';
  String _route = 'All';
  String _zone = 'All';
  String _sortOrder = 'Nearest First';

  @override
  void initState() {
    super.initState();
    _refreshLocation(showMessage: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshLocation({bool showMessage = true}) async {
    final requestId = ++_locationRequestId;
    if (mounted) {
      setState(() {
        _isRefreshingLocation = true;
        _position = null;
        _locationName = null;
        _locationUpdatedAt = null;
      });
    }

    final position = await _locationService.getCurrentPosition(
      autoOpenSettings: false,
      forceLocationManager: true,
    );
    if (!mounted || requestId != _locationRequestId) return;

    String? locationName;

    if (position != null) {
      try {
        final placemarks = await native_geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;

          final parts = [
            placemark.subLocality,
            placemark.locality,
            placemark.administrativeArea,
          ].whereType<String>().where((part) => part.isNotEmpty).toSet();

          if (parts.isNotEmpty) {
            locationName = parts.join(', ');
          }
        }
      } catch (error) {
        debugPrint('Nearby stores reverse geocoding failed: $error');
      }

      locationName ??=
          '${position.latitude.toStringAsFixed(4)}, '
          '${position.longitude.toStringAsFixed(4)}';
    }

    if (!mounted || requestId != _locationRequestId) return;

    setState(() {
      _position = position;
      _locationName = locationName;
      _locationUpdatedAt = position == null ? null : DateTime.now();
      _isRefreshingLocation = false;
    });

    if (showMessage && position == null) {
      CustomSnackBar.showWarning(
        context,
        'Unable to get your location. Check GPS and location permission.',
      );
    }
  }

  Future<void> _refreshAll() async {
    ref.invalidate(approvedNearbyVisitsProvider);
    await _refreshLocation();
  }

  double? _distanceKm(PartnerDetailedInfo partner) {
    if (_position == null ||
        partner.latitude == null ||
        partner.longitude == null) {
      return null;
    }

    return const geo.Distance().as(
      geo.LengthUnit.Kilometer,
      geo.LatLng(_position!.latitude, _position!.longitude),
      geo.LatLng(partner.latitude!, partner.longitude!),
    );
  }

  List<PartnerDetailedInfo> _filteredStores(
    List<PartnerDetailedInfo> stores,
    List<Visit> visits,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = stores.where((store) {
      final matchesQuery =
          query.isEmpty ||
          [
            store.shopName,
            store.name,
            store.address,
            store.mobile,
            store.id?.toString(),
          ].whereType<String>().any(
            (value) => value.toLowerCase().contains(query),
          );

      final matchesTerritory =
          _territory == 'All' || store.districtName == _territory;

      final matchesArea = _area == 'All' || store.postcodeDisplay == _area;

      final matchesRoute = _route == 'All' || store.postcodeDisplay == _route;

      final matchesZone = _zone == 'All' || store.districtName == _zone;

      final matchesStoreFilter = switch (_storeFilter) {
        'Nearby (<1 km)' => (_distanceKm(store) ?? double.infinity) < 1,
        _ => true,
      };

      return matchesQuery &&
          matchesTerritory &&
          matchesArea &&
          matchesRoute &&
          matchesZone &&
          matchesStoreFilter;
    }).toList();

    switch (_sortOrder) {
      case 'A–Z':
        filtered.sort(
          (a, b) => (a.shopName ?? a.name ?? '').compareTo(
            b.shopName ?? b.name ?? '',
          ),
        );
        break;

      case 'Farthest First':
        filtered.sort((a, b) {
          final distanceA = _distanceKm(a);
          final distanceB = _distanceKm(b);

          if (distanceA == null) {
            return distanceB == null ? 0 : 1;
          }

          if (distanceB == null) return -1;

          return distanceB.compareTo(distanceA);
        });
        break;

      default:
        filtered.sort(
          (a, b) => (_distanceKm(a) ?? double.infinity).compareTo(
            _distanceKm(b) ?? double.infinity,
          ),
        );
    }

    return filtered;
  }

  List<String> _optionsFor(
    List<PartnerDetailedInfo> stores,
    String Function(PartnerDetailedInfo) valueOf,
  ) {
    final values =
        stores.map(valueOf).where((value) => value.isNotEmpty).toSet().toList()
          ..sort();

    return ['All', ...values];
  }

  List<PartnerDetailedInfo> _storesFromApprovedVisits(List<Visit> visits) {
    final stores = <PartnerDetailedInfo>[];
    final addedPartnerIds = <int>{};

    for (final visit in visits) {
      final partner = visit.partnerInfo;
      final partnerId = partner?.partnerId;

      if (partner == null ||
          partnerId == null ||
          !addedPartnerIds.add(partnerId)) {
        continue;
      }

      stores.add(
        PartnerDetailedInfo(
          id: partnerId,
          name: partner.partnerName,
          shopName: partner.partnerShopName,
          address: partner.partnerShopAddress,
          mobile: partner.partnerPhone,
          depotType: partner.partnerType,
          postcodeDisplay: visit.postcodeName,
          districtName: visit.districtName,
          latitude: partner.partnerLat,
          longitude: partner.partnerLong,
          imageUrl: partner.image,
        ),
      );
    }

    return stores;
  }

  Visit? _visitFor(List<Visit> visits, PartnerDetailedInfo partner) {
    for (final visit in visits) {
      if (visit.visitTargetType == VisitTargetType.partner &&
          visit.partnerInfo?.partnerId == partner.id) {
        return visit;
      }
    }

    return null;
  }

  String _visitPurpose(Visit? visit) {
    final notes = visit?.notes?.trim();
    if (notes != null && notes.isNotEmpty) {
      return notes;
    }

    return visit?.visitPurposeDisplay?.trim().isNotEmpty == true
        ? visit!.visitPurposeDisplay!.trim()
        : '—';
  }

  Future<void> _startVisit(Visit? visit) async {
    if (visit?.status == VisitStatus.started) {
      await Navigator.of(
        context,
      ).push(ScaleRoute(page: InVisit(visit: visit!)));
      return;
    }

    if (visit?.status != VisitStatus.approved || visit?.id == null) {
      CustomSnackBar.showWarning(
        context,
        'There is no approved visit plan for this store today.',
      );
      return;
    }

    final result = await ref
        .read(visitRepositoryProvider)
        .startVisit(visit!.id!, ref.read(authProvider).token);

    if (!mounted) return;

    if (result.isSuccess) {
      CustomSnackBar.showSuccess(context, 'Visit started.');

      ref.invalidate(approvedNearbyVisitsProvider);
    } else {
      CustomSnackBar.showError(
        context,
        result.errorMessage ?? 'Unable to start this visit.',
      );
    }
  }

  void _showStoreDetails(PartnerDetailedInfo store, Visit? visit) {
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.shopName ?? store.name ?? 'Retailer',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _detailLine('Retailer ID', store.id?.toString() ?? '—'),
                  _detailLine(
                    'Location',
                    StoreLocationText.cachedValue(
                          store.latitude,
                          store.longitude,
                        ) ??
                        'Loading location...',
                  ),
                  _detailLine('Phone', store.mobile ?? 'Not available'),
                  _detailLine(
                    'Visit status',
                    visit?.statusDisplay ?? 'Approved',
                  ),
                  _detailLine('Visit date', visit?.visitDate ?? '—'),
                  _detailLine(
                    'Expected time',
                    visit?.expectedTime == null
                        ? '—'
                        : doubleToAmPm(visit!.expectedTime!),
                  ),
                  _detailLine('Purpose', _visitPurpose(visit)),
                  _detailLine('Priority', visit?.priority ?? '—'),
                  _detailLine('Notes', visit?.notes ?? 'No notes'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailLine(String label, String value) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: themeData.textTheme.bodyMedium?.copyWith(
                color: colorScheme.tertiaryFixed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: themeData.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    final visitsAsync = ref.watch(approvedNearbyVisitsProvider);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Nearby Stores',
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          _viewToggle(),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshAll,
            icon: Icon(Icons.refresh, color: colorScheme.primary),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: visitsAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          ),
          error: (error, stackTrace) => _loadError(),
          data: (approvedVisits) {
            final stores = _storesFromApprovedVisits(approvedVisits);

            final filteredStores = _filteredStores(stores, approvedVisits);

            return Column(
              children: [
                _locationCard(),
                _searchBar(),
                if (_showFilters) _filterRow(stores),
                _summaryRow(
                  assigned: approvedVisits.length,
                  nearby: stores.where((store) {
                    final distance = _distanceKm(store);
                    return distance != null && distance < 1;
                  }).length,
                  visited: approvedVisits.length,
                ),
                Expanded(
                  child: _showMap
                      ? _mapView(filteredStores)
                      : _storesList(filteredStores, approvedVisits),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _viewToggle() {
    final themeData = Theme.of(context);
    final colors = themeData.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleItem('List', !_showMap),
          _toggleItem('Map', _showMap),
        ],
      ),
    );
  }

  Widget _toggleItem(String label, bool selected) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        setState(() => _showMap = label == 'Map');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.surface : colorScheme.tertiaryFixed,
          ),
        ),
      ),
    );
  }

  Widget _locationCard() {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.location_on, color: colorScheme.tertiaryFixed, size: 28),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _position == null
                      ? 'Current location unavailable'
                      : _locationName ?? 'Your current location',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: themeData.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _position == null
                      ? 'GPS not connected'
                      : 'GPS active · ±${_position!.accuracy.round()} m accuracy',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: themeData.textTheme.bodySmall?.copyWith(
                    color: colorScheme.tertiaryFixed,
                  ),
                ),
                if (_locationUpdatedAt != null)
                  Text(
                    'Updated ${DateFormat('h:mm a').format(_locationUpdatedAt!)}',
                    style: themeData.textTheme.labelSmall?.copyWith(
                      color: colorScheme.tertiaryFixed,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            onPressed: _isRefreshingLocation ? null : _refreshLocation,
            child: _isRefreshingLocation
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  )
                : const Text(
                    'Refresh\nLocation',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              cursorColor: colorScheme.primary,
              style: TextStyle(color: colorScheme.onSecondaryContainer),
              decoration: InputDecoration(
                hintText: 'Search stores...',
                hintStyle: TextStyle(color: colorScheme.tertiaryFixed),
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.tertiaryFixed,
                ),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: Icon(
                          Icons.close,
                          color: colorScheme.tertiaryFixed,
                        ),
                      ),
                isDense: true,
                filled: true,
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
            icon: const Icon(Icons.tune, size: 18),
            label: const Text('Filter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.primary,
              side: BorderSide(color: colorScheme.outline),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterRow(List<PartnerDetailedInfo> stores) {
    final territories = _optionsFor(
      stores,
      (store) => store.districtName ?? '',
    );

    final areas = _optionsFor(stores, (store) => store.postcodeDisplay ?? '');

    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          // Horizontally scrollable filters.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Row(
                children: [
                  _allFilterButton(),

                  _filterDropdown('Territory', territories, _territory, (
                    value,
                  ) {
                    setState(() => _territory = value);
                  }),

                  _filterDropdown('Area', areas, _area, (value) {
                    setState(() => _area = value);
                  }),

                  _filterDropdown('Route', areas, _route, (value) {
                    setState(() => _route = value);
                  }),

                  _filterDropdown('Zone', territories, _zone, (value) {
                    setState(() => _zone = value);
                  }),
                ],
              ),
            ),
          ),

          // Fixed sort control on the right.
          Container(
            height: 36,
            padding: const EdgeInsets.only(left: 6, right: 12),
            decoration: BoxDecoration(
              color: themeData.scaffoldBackgroundColor,
              border: Border(
                left: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: DropdownButton<String>(
              value: _sortOrder,
              isDense: true,
              underline: const SizedBox.shrink(),
              dropdownColor: colorScheme.surface,

              // The only visible icon when the menu is closed.
              icon: Icon(Icons.swap_vert, size: 21, color: colorScheme.primary),

              // Hide the selected item's text.
              selectedItemBuilder: (context) {
                return List.generate(3, (_) => const SizedBox.shrink());
              },

              items: [
                DropdownMenuItem(
                  value: 'Nearest First',
                  child: Text('Nearest First'),
                ),
                DropdownMenuItem(
                  value: 'Farthest First',
                  child: Text('Farthest First'),
                ),
                DropdownMenuItem(value: 'A–Z', child: Text('A–Z')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _sortOrder = value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _allFilterButton() {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    final isSelected =
        _storeFilter == 'All' &&
        _territory == 'All' &&
        _area == 'All' &&
        _route == 'All' &&
        _zone == 'All';

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        setState(() {
          _storeFilter = 'All';
          _territory = 'All';
          _area = 'All';
          _route = 'All';
          _zone = 'All';
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          'All',
          style: themeData.textTheme.bodySmall?.copyWith(
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _filterDropdown(
    String label,
    List<String> options,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    final value = options.contains(selected) ? selected : 'All';

    final displayText = value == 'All' ? label : value;

    return PopupMenuButton<String>(
      tooltip: label,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 4),
      color: colorScheme.surface,
      onSelected: onChanged,
      itemBuilder: (context) {
        return options.map((option) {
          return PopupMenuItem<String>(
            value: option,
            child: Text(
              option == 'All' ? 'All' : option,
              style: themeData.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          );
        }).toList();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayText,
              style: themeData.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 17,
              color: colorScheme.tertiaryFixed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow({
    required int assigned,
    required int nearby,
    required int visited,
  }) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    final items = [
      (Icons.storefront_outlined, 'Assigned Visits', assigned),
      (Icons.near_me_outlined, 'Nearby (<1 km)', nearby),
      (Icons.task_alt, 'Approved Visits', visited),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 8),
      child: Row(
        children: items.map((item) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.$1, size: 16, color: colorScheme.primary),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '${item.$3}',
                          overflow: TextOverflow.ellipsis,
                          style: themeData.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: themeData.textTheme.labelSmall?.copyWith(
                      color: colorScheme.tertiaryFixed,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _storesList(List<PartnerDetailedInfo> stores, List<Visit> visits) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    if (stores.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No approved visits match your filters.',
            textAlign: TextAlign.center,
            style: themeData.textTheme.bodyMedium?.copyWith(
              color: colorScheme.tertiaryFixed,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      itemCount: stores.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final store = stores[index];

        return _storeCard(index + 1, store, _visitFor(visits, store));
      },
    );
  }

  Widget _storeCard(int index, PartnerDetailedInfo store, Visit? visit) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    final distanceKm = _distanceKm(store);
    final status = visit?.statusDisplay ?? 'Approved';

    final statusColor =
        visit?.status?.color ??
        (visit?.status == VisitStatus.done
            ? const Color(0xFF21865B)
            : visit?.status == VisitStatus.missed
            ? colorScheme.error
            : colorScheme.tertiaryFixed);

    final imageUrl = _imageUrl(store.imageUrl);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 350;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: colorScheme.primary,
                    child: Text(
                      '$index',
                      style: TextStyle(
                        color: colorScheme.surface,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(9),
                  //   child: SizedBox(
                  //     width: 48,
                  //     height: 48,
                  //     child: imageUrl == null
                  //         ? _imagePlaceholder(store, colorScheme)
                  //         : CachedNetworkImage(
                  //             imageUrl: imageUrl,
                  //             fit: BoxFit.cover,
                  //             placeholder: (context, url) =>
                  //                 _imagePlaceholder(store, colorScheme),
                  //             errorWidget: (context, url, error) =>
                  //                 _imagePlaceholder(store, colorScheme),
                  //           ),
                  //   ),
                  // ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.shopName ?? store.name ?? 'Retailer',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: themeData.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'ID: ${store.id ?? '—'}',
                          style: themeData.textTheme.labelSmall?.copyWith(
                            color: colorScheme.tertiaryFixed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _statusBadge(status, statusColor),
                        const SizedBox(height: 5),
                        _storeRouteBox(store, distanceKm),
                      ],
                    ),
                  ],
                ],
              ),

              if (compact) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: _statusBadge(status, statusColor)),
                    const SizedBox(width: 8),
                    _storeRouteBox(store, distanceKm),
                  ],
                ),
              ],

              const SizedBox(height: 8),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: colorScheme.tertiaryFixed,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: StoreLocationText(
                      latitude: store.latitude,
                      longitude: store.longitude,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              Text(
                'Visit date: ${visit?.visitDate ?? 'Today'}',
                style: themeData.textTheme.labelSmall?.copyWith(
                  color: colorScheme.tertiaryFixed,
                ),
              ),

              const SizedBox(height: 3),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Purpose: ${_visitPurpose(visit)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: themeData.textTheme.labelSmall?.copyWith(
                        color: colorScheme.tertiaryFixed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Priority: ${visit?.priority ?? '—'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: themeData.textTheme.labelSmall?.copyWith(
                        color: colorScheme.tertiaryFixed,
                      ),
                    ),
                  ),
                ],
              ),

              if (visit?.expectedTime != null) ...[
                const SizedBox(height: 3),
                Text(
                  'Expected: ${doubleToAmPm(visit!.expectedTime!)}',
                  style: themeData.textTheme.labelSmall?.copyWith(
                    color: colorScheme.tertiaryFixed,
                  ),
                ),
              ],

              const SizedBox(height: 8),

              _storeActions(store, visit),
            ],
          );
        },
      ),
    );
  }

  Widget _statusBadge(String status, Color statusColor) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 110),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: statusColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _storeActions(PartnerDetailedInfo store, Visit? visit) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 330;

        final actions = [
          _storeAction(
            icon: Icons.near_me_outlined,
            label: 'Navigate',
            onTap: () => _navigateTo(store),
          ),
          _storeAction(
            icon: Icons.call_outlined,
            label: 'Call',
            onTap: () {
              if (store.mobile?.isNotEmpty == true) {
                openDialer(store.mobile!);
              } else {
                CustomSnackBar.showWarning(
                  context,
                  'No phone number is available for this store.',
                );
              }
            },
          ),
          _storeAction(
            icon: Icons.visibility_outlined,
            label: 'View Details',
            onTap: () => _showStoreDetails(store, visit),
          ),
          _storeAction(
            icon: Icons.play_arrow_rounded,
            label: 'Start Visit',
            emphasized: true,
            onTap: () => _startVisit(visit),
          ),
        ];

        if (!narrow) {
          return Row(
            children: [for (final action in actions) Expanded(child: action)],
          );
        }

        return Wrap(
          spacing: 4,
          runSpacing: 6,
          children: [
            for (int i = 0; i < actions.length; i++)
              SizedBox(
                width: (constraints.maxWidth - 4) / 2,
                child: actions[i],
              ),
          ],
        );
      },
    );
  }

  String? _imageUrl(String? path) {
    if (path == null || path.isEmpty) return null;

    final uri = Uri.tryParse(path);

    if (uri?.hasScheme == true) return path;

    final baseUrl = ref.read(serverProvider).baseUrl;

    if (baseUrl.isEmpty) return null;

    return Uri.parse(baseUrl).resolve(path).toString();
  }

  Widget _imagePlaceholder(PartnerDetailedInfo store, ColorScheme colors) {
    final name = store.shopName ?? store.name ?? '';

    return Container(
      color: colors.primary,
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(color: colors.surface, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _storeRouteBox(PartnerDetailedInfo store, double? straightDistanceKm) {
    return StoreRouteBox(
      currentLatitude: _position?.latitude,
      currentLongitude: _position?.longitude,
      storeLatitude: store.latitude,
      storeLongitude: store.longitude,
      straightDistanceKm: straightDistanceKm,
    );
  }

  Widget _storeAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool emphasized = false,
  }) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;

    final actionColor = emphasized
        ? colorScheme.primary
        : colorScheme.tertiaryFixed;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: actionColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                  color: actionColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateTo(PartnerDetailedInfo store) async {
    if (store.latitude == null || store.longitude == null) {
      CustomSnackBar.showWarning(
        context,
        'This store does not have a map location.',
      );
      return;
    }

    final latitude = store.latitude!;
    final longitude = store.longitude!;
    final origin = _position;
    final Uri uri;
    if (origin != null) {
      uri = Uri.https('www.openstreetmap.org', '/directions', {
        'engine': 'fossgis_osrm_car',
        'route': '${origin.latitude},${origin.longitude};$latitude,$longitude',
      });
    } else {
      uri = Uri.https('www.openstreetmap.org', '/', {
        'mlat': '$latitude',
        'mlon': '$longitude',
      }).replace(fragment: 'map=16/$latitude/$longitude');
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      CustomSnackBar.showWarning(context, 'Could not open OpenStreetMap.');
    }
  }

  Widget _mapView(List<PartnerDetailedInfo> stores) {
    return _NearbyStoresMap(
      stores: stores,
      currentLatitude: _position?.latitude,
      currentLongitude: _position?.longitude,
    );
  }

  Widget _loadError() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.store_mall_directory_outlined,
              size: 42,
              color: colors.error,
            ),
            const SizedBox(height: 10),
            Text(
              'Unable to load approved visits.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(approvedNearbyVisitsProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyStoresMap extends StatefulWidget {
  final List<PartnerDetailedInfo> stores;
  final double? currentLatitude;
  final double? currentLongitude;

  const _NearbyStoresMap({
    required this.stores,
    required this.currentLatitude,
    required this.currentLongitude,
  });

  @override
  State<_NearbyStoresMap> createState() => _NearbyStoresMapState();
}

class _NearbyStoresMapState extends State<_NearbyStoresMap> {
  late final flutter_map.MapController _mapController;
  Map<String, StoreRouteInfo> _routes = const {};
  bool _loadingRoutes = false;
  int _requestId = 0;

  String _signature(
    List<PartnerDetailedInfo> stores,
    double? latitude,
    double? longitude,
  ) {
    return '$latitude,$longitude|${stores.map((store) => '${store.id}:${store.latitude},${store.longitude}').join(';')}';
  }

  @override
  void initState() {
    super.initState();
    _mapController = flutter_map.MapController();
    _loadRoutes();
  }

  @override
  void didUpdateWidget(covariant _NearbyStoresMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_signature(
          oldWidget.stores,
          oldWidget.currentLatitude,
          oldWidget.currentLongitude,
        ) !=
        _signature(
          widget.stores,
          widget.currentLatitude,
          widget.currentLongitude,
        )) {
      _loadRoutes();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitAllMarkers();
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadRoutes() async {
    final requestId = ++_requestId;
    if (widget.currentLatitude == null || widget.currentLongitude == null) {
      setState(() {
        _routes = const {};
        _loadingRoutes = false;
      });
      return;
    }

    setState(() => _loadingRoutes = true);
    final routes = await StoreRouteBox.fetchRoutesForStores(
      currentLatitude: widget.currentLatitude,
      currentLongitude: widget.currentLongitude,
      stores: widget.stores,
    );
    if (!mounted || requestId != _requestId) return;

    setState(() {
      _routes = routes;
      _loadingRoutes = false;
    });
  }

  void _fitAllMarkers() {
    final points = <geo.LatLng>[
      for (final store in widget.stores)
        if (store.latitude != null && store.longitude != null)
          geo.LatLng(store.latitude!, store.longitude!),
      if (widget.currentLatitude != null && widget.currentLongitude != null)
        geo.LatLng(widget.currentLatitude!, widget.currentLongitude!),
    ];

    if (points.isEmpty) return;
    if (points.length == 1) {
      _mapController.move(points.first, 15);
      return;
    }

    _mapController.fitCamera(
      flutter_map.CameraFit.bounds(
        bounds: flutter_map.LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(48),
        maxZoom: 15,
      ),
    );
  }

  String _routeKey(PartnerDetailedInfo store) {
    return StoreRouteBox._key(
      widget.currentLatitude!,
      widget.currentLongitude!,
      store.latitude!,
      store.longitude!,
    );
  }

  double? _straightDistanceKm(PartnerDetailedInfo store) {
    if (widget.currentLatitude == null ||
        widget.currentLongitude == null ||
        store.latitude == null ||
        store.longitude == null) {
      return null;
    }
    return const geo.Distance().as(
      geo.LengthUnit.Kilometer,
      geo.LatLng(widget.currentLatitude!, widget.currentLongitude!),
      geo.LatLng(store.latitude!, store.longitude!),
    );
  }

  String _routeSummary(PartnerDetailedInfo store) {
    if (store.latitude == null || store.longitude == null) {
      return 'Store location unavailable';
    }
    if (widget.currentLatitude == null || widget.currentLongitude == null) {
      return 'Current location unavailable';
    }

    final route = _routes[_routeKey(store)];
    if (route != null) {
      final distance = route.distanceKm.toStringAsFixed(
        route.distanceKm < 10 ? 1 : 0,
      );
      return 'Road: $distance km · ${route.durationMinutes} min';
    }

    final directDistance = _straightDistanceKm(store);
    if (directDistance == null) return 'Route unavailable';
    final distance = directDistance.toStringAsFixed(
      directDistance < 10 ? 1 : 0,
    );
    return 'Direct: ~$distance km · ~${(directDistance * 2).ceil()} min';
  }

  String _markerSnippet(PartnerDetailedInfo store) {
    final summary = _routeSummary(store);
    return summary.startsWith('Direct:') ? '$summary (estimate)' : summary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mapStores = widget.stores
        .where((store) => store.latitude != null && store.longitude != null)
        .toList();
    final center =
        widget.currentLatitude != null && widget.currentLongitude != null
        ? geo.LatLng(widget.currentLatitude!, widget.currentLongitude!)
        : mapStores.isNotEmpty
        ? geo.LatLng(mapStores.first.latitude!, mapStores.first.longitude!)
        : null;

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: center == null
                  ? Center(
                      child: Text(
                        'No retailer coordinates are available.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.tertiaryFixed,
                        ),
                      ),
                    )
                  : flutter_map.FlutterMap(
                      mapController: _mapController,
                      options: flutter_map.MapOptions(
                        initialCenter: center,
                        initialZoom: 12,
                        onMapReady: _fitAllMarkers,
                      ),
                      children: [
                        flutter_map.TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.tirzok.tirzokdms',
                        ),
                        flutter_map.MarkerLayer(
                          markers: [
                            for (
                              var index = 0;
                              index < mapStores.length;
                              index++
                            )
                              flutter_map.Marker(
                                point: geo.LatLng(
                                  mapStores[index].latitude!,
                                  mapStores[index].longitude!,
                                ),
                                width: 42,
                                height: 42,
                                child: Tooltip(
                                  message:
                                      '${mapStores[index].shopName ?? mapStores[index].name ?? 'Retailer'}\n'
                                      '${_markerSnippet(mapStores[index])}',
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: colors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: colors.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (widget.currentLatitude != null &&
                                widget.currentLongitude != null)
                              flutter_map.Marker(
                                point: geo.LatLng(
                                  widget.currentLatitude!,
                                  widget.currentLongitude!,
                                ),
                                width: 40,
                                height: 40,
                                child: Tooltip(
                                  message: 'Your current location',
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.tertiary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.my_location,
                                      color: colors.onTertiary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        flutter_map.SimpleAttributionWidget(
                          source: const Text('OpenStreetMap contributors'),
                          onTap: () {
                            launchUrl(
                              Uri.https('www.openstreetmap.org', '/copyright'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Store distances & travel times',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.primaryContainer
                          ),
                        ),
                      ),
                      if (_loadingRoutes)
                        const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: widget.stores.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: colors.outlineVariant),
                    itemBuilder: (context, index) {
                      final store = widget.stores[index];
                      final hasCoordinates =
                          store.latitude != null && store.longitude != null;

                      return ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        leading: CircleAvatar(
                          radius: 15,
                          backgroundColor: colors.primaryContainer,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(
                          store.shopName ?? store.name ?? 'Retailer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                              color: colors.tertiaryFixed,

                            ),
                        ),
                        subtitle: Text(
                          _routeSummary(store),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.tertiaryFixed,

                            ),
                        ),
                        trailing: hasCoordinates
                            ? Icon(
                                Icons.location_on_outlined,
                                color: colors.primary,
                                size: 19,
                              )
                            : null,
                        onTap: !hasCoordinates
                            ? null
                            : () {
                                _mapController.move(
                                  geo.LatLng(store.latitude!, store.longitude!),
                                  15,
                                );
                              },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
