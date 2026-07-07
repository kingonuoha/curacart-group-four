import 'package:flutter/material.dart';

import '../../app/app_colors.dart';

class _Pharmacy {
  final String name;
  final String address;
  final String distance;
  final double lat;
  final double lng;

  const _Pharmacy({
    required this.name,
    required this.address,
    required this.distance,
    required this.lat,
    required this.lng,
  });
}

final _pharmacies = [
  _Pharmacy(
    name: 'HealthPlus Pharmacy Ikeja',
    address: '42 Awolowo Road, Ikeja, Lagos',
    distance: '0.8 km',
    lat: 6.6018,
    lng: 3.3515,
  ),
  _Pharmacy(
    name: 'MedPlus Pharmacy VI',
    address: '15 Adeola Odeku Street, Victoria Island, Lagos',
    distance: '2.3 km',
    lat: 6.4281,
    lng: 3.4219,
  ),
  _Pharmacy(
    name: 'Bloom Pharmacy Surulere',
    address: '98 Adeniran Ogunsanya Street, Surulere, Lagos',
    distance: '3.1 km',
    lat: 6.5013,
    lng: 3.3620,
  ),
  _Pharmacy(
    name: 'Trust Pharmacy Yaba',
    address: '55 Herbert Macaulay Way, Yaba, Lagos',
    distance: '4.2 km',
    lat: 6.5064,
    lng: 3.3753,
  ),
  _Pharmacy(
    name: 'CarePoint Pharmacy Lekki',
    address: '24 Admiralty Way, Lekki Phase 1, Lagos',
    distance: '5.7 km',
    lat: 6.4416,
    lng: 3.4418,
  ),
];

class NearbyPharmaciesScreen extends StatelessWidget {
  const NearbyPharmaciesScreen({super.key});

  static const route = '/nearby-pharmacies';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Text(
          'Nearby Pharmacies',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [
                  AppColors.surfaceContainerLow,
                  AppColors.surfaceContainerHighest,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_rounded,
                        size: 48,
                        color: AppColors.primaryContainer,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Map View',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final pharmacy in _pharmacies)
                  Positioned(
                    left: ((pharmacy.lng - 3.34) / 0.12) * 250,
                    top: ((6.61 - pharmacy.lat) / 0.20) * 200,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.onPrimary,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ..._pharmacies.map(
            (pharmacy) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_pharmacy_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    pharmacy.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    pharmacy.address,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      pharmacy.distance,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
