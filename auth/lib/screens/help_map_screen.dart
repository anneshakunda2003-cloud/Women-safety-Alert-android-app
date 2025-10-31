import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:auth/utils/location_utils.dart';

class MapHelpRequest {
  final String id;
  final double latitude;
  final double longitude;
  final String description;

  MapHelpRequest({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.description,
  });
}

class HelpMapScreen extends StatefulWidget {
  final double helperLat;
  final double helperLng;
  final List<MapHelpRequest> requests; // pass multiple requests here

  const HelpMapScreen({
    super.key,
    required this.helperLat,
    required this.helperLng,
    required this.requests,
  });

  @override
  State<HelpMapScreen> createState() => _HelpMapScreenState();
}

class _HelpMapScreenState extends State<HelpMapScreen> {
  GoogleMapController? _mapController;
  late CameraPosition _initialCamera;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final Set<Circle> _circles = {};

  BitmapDescriptor? requesterIcon;
  BitmapDescriptor? helperIcon;

  final double _radiusMeters = 1000; // 1 km radius

  @override
  void initState() {
    super.initState();
    _loadCustomIcons();
    _setupMapData();
  }

  Future<void> _loadCustomIcons() async {
    try {
      requesterIcon = await BitmapDescriptor.asset(
        const ImageConfiguration(),
        'assets/icons/requester.png',
      );
    } catch (_) {
      requesterIcon = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueRed,
      );
    }

    try {
      helperIcon = await BitmapDescriptor.asset(
        const ImageConfiguration(),
        'assets/icons/helper.png',
      );
    } catch (_) {
      helperIcon = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueGreen,
      );
    }

    if (mounted) setState(() {}); // refresh after icons load
  }

  void _setupMapData() {
    // Initial camera at helper’s location
    _initialCamera = CameraPosition(
      target: LatLng(widget.helperLat, widget.helperLng),
      zoom: 14,
    );

    // Add helper marker
    _markers.add(
      Marker(
        markerId: const MarkerId('helper'),
        position: LatLng(widget.helperLat, widget.helperLng),
        infoWindow: const InfoWindow(title: 'Helper'),
        icon:
            helperIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    // Add circle boundary of 1 km around helper
    _circles.add(
      Circle(
        circleId: const CircleId('helper_boundary'),
        center: LatLng(widget.helperLat, widget.helperLng),
        //radius: _radiusMeters,
        radius: 1000, // 1 km
        fillColor: const Color.fromRGBO(0, 0, 255, 0.1),
        //fillColor: Colors.blue.withValues(alpha: 0.1),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      ),
    );

    // Filter requests within 1 km
    for (final req in widget.requests) {
      final distance = LocationUtils.distanceBetweenMeters(
        widget.helperLat,
        widget.helperLng,
        req.latitude,
        req.longitude,
      );

      if (distance <= _radiusMeters) {
        _markers.add(
          Marker(
            markerId: MarkerId(req.id),
            position: LatLng(req.latitude, req.longitude),
            infoWindow: InfoWindow(title: req.description),
            icon:
                requesterIcon ??
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Help Requests (1 km)')),
      body: GoogleMap(
        initialCameraPosition: _initialCamera,
        markers: _markers,
        polylines: _polylines,
        circles: _circles,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onMapCreated: (controller) {
          _mapController = controller;
          // Optionally, zoom to helper location
          _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(widget.helperLat, widget.helperLng),
              14,
            ),
          );
        },
      ),
    );
  }
}
