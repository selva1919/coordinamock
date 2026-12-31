import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class FestivalVenuePin {
  const FestivalVenuePin({
    required this.name,
    required this.detail,
    required this.coordinates,
    required this.xFactor,
    required this.yFactor,
    required this.icon,
  });

  final String name;
  final String detail;
  final String coordinates;
  final double xFactor;
  final double yFactor;
  final IconData icon;

  String get googleMapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('$name $coordinates')}';
}

class FestivalMapCard extends StatefulWidget {
  const FestivalMapCard({super.key});

  @override
  State<FestivalMapCard> createState() => _FestivalMapCardState();
}

class _FestivalMapCardState extends State<FestivalMapCard> {
  static const _pins = [
    FestivalVenuePin(
      name: 'Maple Street Square',
      detail: 'Opening Lantern Parade • Main Plaza',
      coordinates: '12.9716,77.5946',
      xFactor: 0.48,
      yFactor: 0.44,
      icon: Icons.celebration,
    ),
    FestivalVenuePin(
      name: 'East Lawn Pavilion',
      detail: 'Community Food Fair • 12 Stalls',
      coordinates: '12.9722,77.5958',
      xFactor: 0.77,
      yFactor: 0.34,
      icon: Icons.restaurant,
    ),
    FestivalVenuePin(
      name: 'Bandstand Stage',
      detail: 'Acoustic Folk & Kids Stage',
      coordinates: '12.9711,77.5936',
      xFactor: 0.22,
      yFactor: 0.62,
      icon: Icons.music_note,
    ),
    FestivalVenuePin(
      name: 'Community Hall',
      detail: 'Craft Workshop & Volunteer Desk',
      coordinates: '12.9725,77.5934',
      xFactor: 0.28,
      yFactor: 0.24,
      icon: Icons.home_work,
    ),
    FestivalVenuePin(
      name: 'Main Gate First-Aid',
      detail: 'Entry, Info Booth & Water Refill',
      coordinates: '12.9708,77.5952',
      xFactor: 0.68,
      yFactor: 0.74,
      icon: Icons.medical_services,
    ),
  ];

  int _selectedIndex = 0;

  Future<void> _copyGoogleMapsLink(FestivalVenuePin pin) async {
    await Clipboard.setData(ClipboardData(text: pin.googleMapsUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Google Maps link copied for ${pin.name}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _pins[_selectedIndex];

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 196,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _VenueMapPainter(
                          isDark: isDark,
                          roadColor: isDark
                              ? const Color(0xFF283635)
                              : const Color(0xFFFFFFFF),
                          parkColor: isDark
                              ? const Color(0xFF1A3A35)
                              : const Color(0xFFD5EDE4),
                          bgColor: isDark
                              ? const Color(0xFF162020)
                              : const Color(0xFFEBF2F0),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: (isDark ? Colors.black : Colors.white)
                              .withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.map_outlined,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Google Maps Venue',
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ...List.generate(_pins.length, (index) {
                      final pin = _pins[index];
                      final isSelected = index == _selectedIndex;
                      final left = constraints.maxWidth * pin.xFactor - 18;
                      final top = constraints.maxHeight * pin.yFactor - 18;

                      return Positioned(
                        left: left.clamp(6.0, constraints.maxWidth - 42),
                        top: top.clamp(34.0, constraints.maxHeight - 42),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedIndex = index),
                          child: AnimatedScale(
                            scale: isSelected ? 1.18 : 1.0,
                            duration: const Duration(milliseconds: 180),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.tertiary
                                    : colors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                pin.icon,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.name,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selected.detail,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: () => _copyGoogleMapsLink(selected),
                  icon: const Icon(Icons.directions, size: 18),
                  label: const Text('Navigate'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VenueMapPainter extends CustomPainter {
  _VenueMapPainter({
    required this.isDark,
    required this.roadColor,
    required this.parkColor,
    required this.bgColor,
  });

  final bool isDark;
  final Color roadColor;
  final Color parkColor;
  final Color bgColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    // Park lawns
    final parkPaint = Paint()..color = parkColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.14, size.width * 0.36,
            size.height * 0.62),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.56, size.height * 0.18, size.width * 0.36,
            size.height * 0.64),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    // Roads
    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.50),
      Offset(size.width, size.height * 0.42),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.50, 0),
      Offset(size.width * 0.46, size.height),
      roadPaint,
    );

    // Subtle secondary lane
    final lanePaint = Paint()
      ..color = roadColor.withValues(alpha: 0.75)
      ..strokeWidth = 6;
    canvas.drawLine(
      Offset(0, size.height * 0.80),
      Offset(size.width, size.height * 0.72),
      lanePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VenueMapPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.roadColor != roadColor ||
        oldDelegate.parkColor != parkColor ||
        oldDelegate.bgColor != bgColor;
  }
}
