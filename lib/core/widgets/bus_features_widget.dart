import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Static icon map  (matches all 24 BUS_FEATURE_CHOICES from the backend)
// ─────────────────────────────────────────────────────────────────────────────
const Map<String, IconData> _kFeatureIcons = {
  'ac':                 Icons.ac_unit_rounded,
  'wifi':               Icons.wifi_rounded,
  'tv':                 Icons.tv_rounded,
  'charging':           Icons.bolt_rounded,
  'water':              Icons.water_drop_rounded,
  'blanket':            Icons.king_bed_rounded,
  'gps':                Icons.gps_fixed_rounded,
  'readinglight':       Icons.lightbulb_rounded,
  'reclinerseat':       Icons.chair_rounded,
  'toilet':             Icons.wc_rounded,
  'snacks':             Icons.fastfood_rounded,
  'curtains':           Icons.curtains_rounded,
  'firstaid':           Icons.medical_services_rounded,
  'cctv':               Icons.videocam_rounded,
  'music':              Icons.music_note_rounded,
  'footrest':           Icons.accessibility_new_rounded,
  'fan':                Icons.air_rounded,
  'windowseat':         Icons.window_rounded,
  'emergencyexit':      Icons.emergency_rounded,
  'securityguard':      Icons.security_rounded,
  'heater':             Icons.thermostat_rounded,
  'doubledecker':       Icons.layers_rounded,
  'luxury':             Icons.diamond_rounded,
  'adjustableheadrest': Icons.airline_seat_recline_extra_rounded,
};

// ─────────────────────────────────────────────────────────────────────────────
//  Human-readable short labels
// ─────────────────────────────────────────────────────────────────────────────
const Map<String, String> _kFeatureLabels = {
  'ac':                 'AC',
  'wifi':               'WiFi',
  'tv':                 'TV',
  'charging':           'Charging',
  'water':              'Water',
  'blanket':            'Blanket',
  'gps':                'GPS',
  'readinglight':       'Reading Light',
  'reclinerseat':       'Recliner',
  'toilet':             'Toilet',
  'snacks':             'Snacks',
  'curtains':           'Curtains',
  'firstaid':           'First Aid',
  'cctv':               'CCTV',
  'music':              'Music',
  'footrest':           'Foot Rest',
  'fan':                'Fan',
  'windowseat':         'Window Seat',
  'emergencyexit':      'Emrg. Exit',
  'securityguard':      'Security',
  'heater':             'Heater',
  'doubledecker':       'Dbl. Decker',
  'luxury':             'Luxury',
  'adjustableheadrest': 'Headrest',
};

/// Normalises a feature name string to a lookup key.
String _key(String name) =>
    name.toLowerCase().replaceAll(' ', '').replaceAll('_', '');

/// Returns the [IconData] for [name], falling back to a generic check icon.
IconData featureIcon(String name) =>
    _kFeatureIcons[_key(name)] ?? Icons.check_circle_outline_rounded;

/// Returns the short display label for [name].
String featureLabel(String name) {
  final k = _key(name);
  if (_kFeatureLabels.containsKey(k)) return _kFeatureLabels[k]!;
  // Capitalise first letter as fallback
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Internal helpers to pull name / iconUrl out of any feature representation
// ─────────────────────────────────────────────────────────────────────────────
String _extractName(dynamic f) {
  if (f == null) return '';
  if (f is String) return f;
  try {
    final n = f.name;
    if (n is String) return n;
  } catch (_) {}
  if (f is Map) return (f['name'] as String?) ?? '';
  return '';
}

String? _extractIconUrl(dynamic f) {
  if (f == null) return null;
  try {
    final ic = f.icon;
    if (ic is String && ic.trim().isNotEmpty) return ic.trim();
  } catch (_) {}
  if (f is Map) {
    final ic = f['icon'];
    if (ic is String && ic.trim().isNotEmpty) return ic.trim();
  }
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────
//  _FeatureIconWidget  — shows network image if URL provided, else Material icon
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureIconWidget extends StatelessWidget {
  final String name;
  final String? iconUrl;
  final double size;
  final Color color;

  const _FeatureIconWidget({
    required this.name,
    required this.size,
    required this.color,
    this.iconUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (iconUrl != null && iconUrl!.isNotEmpty) {
      return Image.network(
        iconUrl!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        color: color,
        colorBlendMode: BlendMode.srcIn,
        errorBuilder: (_, __, ___) =>
            Icon(featureIcon(name), size: size, color: color),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : Icon(featureIcon(name), size: size, color: color),
      );
    }
    return Icon(featureIcon(name), size: size, color: color);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BusFeatureChip  — a single chip used in both screens
//
//  compact: true  → icon-only pill (with tooltip) — used in search results list
//  compact: false → icon + label pill              — used in bus detail/layout
// ─────────────────────────────────────────────────────────────────────────────
class BusFeatureChip extends StatelessWidget {
  final String name;
  final String? iconUrl;

  /// When true renders icon-only with a tooltip; used in the search results card.
  final bool compact;

  const BusFeatureChip({
    super.key,
    required this.name,
    this.iconUrl,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final label = featureLabel(name);
    const iconSize = 13.0;

    final iconWidget = _FeatureIconWidget(
      name: name,
      iconUrl: iconUrl,
      size: compact ? 14.0 : iconSize,
      color: AppColor.primary,
    );

    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColor.lightPrimary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColor.primary.withValues(alpha: 0.20),
          width: 1,
        ),
      ),
      child: compact
          ? iconWidget
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                iconWidget,
                const SizedBox(width: 5),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                ),
              ],
            ),
    );

    if (compact) {
      return Tooltip(message: label, child: chip);
    }
    return chip;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BusFeaturesSection
//  Full card with header + all chips — placed below the seat map in
//  bus_detail.dart (the seat-selection / bus layout screen).
// ─────────────────────────────────────────────────────────────────────────────
class BusFeaturesSection extends StatelessWidget {
  final List<dynamic> features;

  const BusFeaturesSection({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title row ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColor.lightPrimary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.stars_rounded,
                    size: 15, color: AppColor.primary),
              ),
              const SizedBox(width: 10),
              Text(
                'Amenities',
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColor.darkColor,
                    ),
              ),
              const Spacer(),
              // Feature count badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColor.lightPrimary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${features.length}',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEFF2F5)),
          const SizedBox(height: 12),

          // ── Feature chips (icon + label) ──
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: features.map((f) {
              return BusFeatureChip(
                name: _extractName(f),
                iconUrl: _extractIconUrl(f),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BusFeaturesCompactRow
//  Icon-only chips with +N overflow — placed inside each bus card in the
//  search results screen (route_detail_page / bus_container.dart).
// ─────────────────────────────────────────────────────────────────────────────
class BusFeaturesCompactRow extends StatelessWidget {
  final List<dynamic> features;

  /// Maximum icon chips shown before the "+N" overflow badge appears.
  final int maxVisible;

  const BusFeaturesCompactRow({
    super.key,
    required this.features,
    this.maxVisible = 5,
  });

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();

    final visible = features.take(maxVisible).toList();
    final overflow = features.length - visible.length;

    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: [
        ...visible.map((f) => BusFeatureChip(
              name: _extractName(f),
              iconUrl: _extractIconUrl(f),
              compact: true,
            )),
        if (overflow > 0)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              color: AppColor.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColor.borderColor),
            ),
            child: Text(
              '+$overflow',
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: AppColor.lightColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
            ),
          ),
      ],
    );
  }
}
