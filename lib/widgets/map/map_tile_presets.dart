import 'package:flutter_map/flutter_map.dart';

/// Proveedores de mosaicos compatibles con Flutter Web y móvil.
enum CitizenMapStyle { roadmap, satellite, osm }

extension CitizenMapStyleX on CitizenMapStyle {
  String get label {
    switch (this) {
      case CitizenMapStyle.roadmap:
        return 'Calles';
      case CitizenMapStyle.satellite:
        return 'Satélite';
      case CitizenMapStyle.osm:
        return 'OpenStreetMap';
    }
  }

  TileLayer buildTileLayer() {
    switch (this) {
      case CitizenMapStyle.roadmap:
        return TileLayer(
          urlTemplate: 'https://mt{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
          subdomains: const ['0', '1', '2', '3'],
          userAgentPackageName: 'mx.gob.baches.citizen_app',
          maxNativeZoom: 20,
          maxZoom: 21,
        );
      case CitizenMapStyle.satellite:
        return TileLayer(
          urlTemplate: 'https://mt{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
          subdomains: const ['0', '1', '2', '3'],
          userAgentPackageName: 'mx.gob.baches.citizen_app',
          maxNativeZoom: 20,
          maxZoom: 21,
        );
      case CitizenMapStyle.osm:
        return TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'mx.gob.baches.citizen_app',
          maxNativeZoom: 19,
          maxZoom: 20,
        );
    }
  }
}
