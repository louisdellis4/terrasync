import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class NewParcelScreen extends StatefulWidget {
  const NewParcelScreen({super.key});
  @override
  State<NewParcelScreen> createState() => _NewParcelScreenState();
}

class _NewParcelScreenState extends State<NewParcelScreen> {
  final _nameCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _mapCtrl = MapController();
  Timer? _debounce;
  double? _lat, _lng;
  String _locationName = '';
  bool _gpsLoading = false;
  bool _creating = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _areaCtrl.dispose();
    _searchCtrl.dispose(); _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      final lang = context.read<AppStateProvider>().lang;
      context.read<ParcelProvider>().search(q, lang: lang);
    });
  }

  Future<void> _useGps() async {
    setState(() => _gpsLoading = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) throw Exception('GPS refusé');
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium, timeLimit: const Duration(seconds: 12));
      _mapCtrl.move(LatLng(pos.latitude, pos.longitude), 14);
      _selectLocation(pos.latitude, pos.longitude);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'accéder au GPS')));
    }
    if (mounted) setState(() => _gpsLoading = false);
  }

  void _selectLocation(double lat, double lng, {String? name}) {
    setState(() { _lat = lat; _lng = lng; _locationName = name ?? '${lat.toStringAsFixed(4)}°N, ${lng.toStringAsFixed(4)}°E'; });
    context.read<ParcelProvider>().closeDropdown();
  }

  Future<void> _create() async {
    if (_lat == null) return;
    final name = _nameCtrl.text.trim().isEmpty ? (_locationName.isNotEmpty ? _locationName.split(',').first : 'Parcelle') : _nameCtrl.text.trim();
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    setState(() => _creating = true);
    final auth = context.read<AuthProvider>();
    final parcelP = context.read<ParcelProvider>();
    final l = context.read<AppStateProvider>().lang;
    await parcelP.createParcel(userId: auth.user?.id ?? 'demo', name: name, lat: _lat!, lng: _lng!, locationName: _locationName, areaHa: area, lang: l);
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(Routes.parcelDetail);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final parcelP = context.watch<ParcelProvider>();
    final hasPin = _lat != null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l == 'fr' ? 'Nouvelle Parcelle' : 'New Parcel', style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.bg, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () => Navigator.of(context).pop()),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom + Surface
                TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: l == 'fr' ? 'Nom de la parcelle' : 'Parcel name', hintText: l == 'fr' ? 'Ex: Parcelle Nord...' : 'E.g.: North Field...', prefixIcon: const Icon(Icons.label_outline, size: 20))),
                const SizedBox(height: 14),
                TextField(controller: _areaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l == 'fr' ? 'Surface (ha)' : 'Area (ha)', prefixIcon: const Icon(Icons.straighten, size: 20))),
                const SizedBox(height: 20),
                SectionLabel('📍 ${l == 'fr' ? 'LOCALISATION' : 'LOCATION'}'),
                // Recherche
                TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: l == 'fr' ? 'Rechercher un lieu...' : 'Search location...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); parcelP.closeDropdown(); }) : null,
                  ),
                ),
                const SizedBox(height: 10),
                // GPS button
                GestureDetector(
                  onTap: _gpsLoading ? null : _useGps,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.greenAccent.withValues(alpha: 0.3))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _gpsLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppColors.greenAccent))) : const Icon(Icons.my_location, size: 16, color: AppColors.greenAccent),
                      const SizedBox(width: 8),
                      Text(l == 'fr' ? 'Utiliser ma position GPS' : 'Use GPS location', style: const TextStyle(fontSize: 13, color: AppColors.greenAccent, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                // Map
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 280,
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapCtrl,
                          options: MapOptions(
                            initialCenter: LatLng(_lat ?? 46.8, _lng ?? 2.3),
                            initialZoom: hasPin ? 14 : 6,
                            onTap: (_, latlng) {
                              _selectLocation(latlng.latitude, latlng.longitude);
                              _mapCtrl.move(latlng, 14);
                            },
                          ),
                          children: [
                            TileLayer(urlTemplate: parcelP.isSatellite ? AppConfig.satTileUrl : AppConfig.osmTileUrl),
                            if (hasPin) MarkerLayer(markers: [Marker(point: LatLng(_lat!, _lng!), width: 30, height: 40, child: const PinMarker())]),
                          ],
                        ),
                        // Map/Satellite toggle
                        Positioned(top: 10, right: 10, child: _MapToggle(isSatellite: parcelP.isSatellite, onToggle: parcelP.toggleSatellite, l: l)),
                        if (!hasPin) Positioned(
                          bottom: 14, left: 0, right: 0,
                          child: Center(child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)]),
                            child: Text(l == 'fr' ? 'Touchez pour placer un repère' : 'Tap to drop a pin', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          )),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasPin) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      const Text('✅', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_locationName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                    ]),
                  ),
                ],
              ],
            ),
          ),
          // Search dropdown
          if (parcelP.showDropdown && parcelP.searchResults.isNotEmpty)
            Positioned(
              top: 140, left: 20, right: 20,
              child: Material(
                elevation: 8, borderRadius: BorderRadius.circular(14),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: parcelP.searchResults.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderLight),
                    itemBuilder: (_, i) {
                      final r = parcelP.searchResults[i];
                      return ListTile(
                        dense: true,
                        title: Text(r.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text(r.full, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        onTap: () {
                          _searchCtrl.text = r.label;
                          _selectLocation(r.lat, r.lng, name: r.label);
                          _mapCtrl.move(LatLng(r.lat, r.lng), 14);
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          // Bottom CTA
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 20),
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.bg.withValues(alpha: 0), AppColors.bg], stops: const [0, 0.3])),
              child: AppButton(
                label: _creating ? (l == 'fr' ? 'Création...' : 'Creating...') : (l == 'fr' ? '✓ Créer la parcelle' : '✓ Create parcel'),
                gold: true, full: true,
                disabled: !hasPin || _creating,
                onPressed: _create,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapToggle extends StatelessWidget {
  final bool isSatellite;
  final VoidCallback onToggle;
  final String l;
  const _MapToggle({required this.isSatellite, required this.onToggle, required this.l});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(isSatellite ? Icons.map_outlined : Icons.satellite_outlined, size: 14, color: AppColors.green),
          const SizedBox(width: 5),
          Text(isSatellite ? (l == 'fr' ? 'Carte' : 'Map') : (l == 'fr' ? 'Satellite' : 'Satellite'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green)),
        ]),
      ),
    );
  }
}
