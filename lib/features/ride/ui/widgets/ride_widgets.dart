import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/features/ride/data/model/driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

/// "Rs 1,250"
String money(int rupees) {
  final s = rupees.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'Rs $b';
}

IconData categoryIcon(RideCategory c) => switch (c) {
  RideCategory.bike => Icons.two_wheeler_rounded,
  RideCategory.mini => Icons.directions_car_filled_outlined,
  RideCategory.goAc => Icons.ac_unit_rounded,
  RideCategory.business => Icons.airline_seat_recline_extra_rounded,
};

/// The grey sheet that sits on top of the map.
class MapSheet extends StatelessWidget {
  const MapSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AkPalette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: AkPalette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: AkPalette.borderStrong, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Black banner with an icon (offline, location delayed, reconnecting…).
class InkBanner extends StatelessWidget {
  const InkBanner({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AkPalette.ink, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

/// Pickup → destination, with the design's dot and square markers.
class RouteSummary extends StatelessWidget {
  const RouteSummary({super.key, required this.pickup, required this.destination});

  final Place pickup;
  final Place destination;

  @override
  Widget build(BuildContext context) {
    Widget row(Widget marker, String label, Place p) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 20, child: Center(child: Padding(padding: const EdgeInsets.only(top: 4), child: marker))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelSmall),
              Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(p.address, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
    return Column(
      children: [
        row(
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AkPalette.ink, width: 3)),
          ),
          'PICKUP',
          pickup,
        ),
        const SizedBox(height: 12),
        row(Container(width: 11, height: 11, color: AkPalette.ink), 'DESTINATION', destination),
      ],
    );
  }
}

/// Square icon tile; filled black when [selected].
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.selected = false, this.size = 44});

  final IconData icon;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: selected ? AkPalette.ink : AkPalette.muted,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: selected ? Colors.white : AkPalette.ink, size: size * 0.5),
  );
}

/// The assigned driver: initials, name, rating, car and plate.
class DriverCard extends StatelessWidget {
  const DriverCard({super.key, required this.driver});

  final Driver driver;

  @override
  Widget build(BuildContext context) {
    final initials = driver.name.split(' ').map((w) => w.isEmpty ? '' : w[0]).take(2).join();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AkPalette.ink,
              child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(driver.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 16),
                      Text(' ${driver.rating.toStringAsFixed(1)}', style: akNumbers.copyWith(fontSize: 13)),
                      Flexible(
                        child: Text(
                          '  ·  ${driver.carColor} ${driver.carModel}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AkPalette.ink, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(driver.plate, style: akNumbers.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.5)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Label ............ value" row for fare breakdowns.
class AmountRow extends StatelessWidget {
  const AmountRow({super.key, required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400, fontSize: bold ? 17 : 15);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: bold ? style : style.copyWith(color: AkPalette.textSecondary))),
          Text(value, style: akNumbers.merge(style)),
        ],
      ),
    );
  }
}
