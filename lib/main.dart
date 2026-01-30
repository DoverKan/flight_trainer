import 'package:flutter/material.dart';

void main() {
  runApp(const FlightTrainerApp());
}

class FlightTrainerApp extends StatelessWidget {
  const FlightTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flight Trainer',
      theme: ThemeData.dark(),
      home: const CockpitMockScreen(),
    );
  }
}

enum FlapsPos { zero, mid, full }
enum GearPos { up, down }

class CockpitMockScreen extends StatefulWidget {
  const CockpitMockScreen({super.key});

  @override
  State<CockpitMockScreen> createState() => _CockpitMockScreenState();
}

class _CockpitMockScreenState extends State<CockpitMockScreen> {
  int activeTopSoftKey = 1;

  // Throttles
  double throttleL = 0;
  double throttleR = 0;
  bool throttlesLinked = false;

  // Flaps + Gear
  FlapsPos flaps = FlapsPos.zero;
  GearPos gear = GearPos.down;

  void _setLeftThrottle(double v) {
    setState(() {
      throttleL = v;
      if (throttlesLinked) throttleR = v;
    });
  }

  void _setRightThrottle(double v) {
    setState(() {
      throttleR = v;
      if (throttlesLinked) throttleL = v;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final double throttlePanelH =
                (c.maxHeight * 0.24).clamp(150.0, 240.0);

            return Column(
              children: [
                // ===== Marco/PFD =====
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 8.0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A3A3A),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: CockpitFrame(
                          onTopButtonPressed: (index) {
                            setState(() => activeTopSoftKey = index);
                          },
                          child: CockpitDisplay(
                            activeTopSoftKey: activeTopSoftKey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ===== Panel inferior (fuera del marco) =====
                SizedBox(
                  height: throttlePanelH,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: ThrottlePanelExternal(
                      linked: throttlesLinked,
                      onToggleLinked: () =>
                          setState(() => throttlesLinked = !throttlesLinked),
                      leftValue: throttleL,
                      rightValue: throttleR,
                      onLeftChanged: _setLeftThrottle,
                      onRightChanged: _setRightThrottle,
                      flaps: flaps,
                      onFlapsChanged: (p) => setState(() => flaps = p),
                      gear: gear,
                      onGearChanged: (g) => setState(() => gear = g),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// =========================
/// MARCO EXTERIOR (BOTONES)
/// =========================

class CockpitFrame extends StatelessWidget {
  final Widget child;
  final ValueChanged<int> onTopButtonPressed;

  const CockpitFrame({
    super.key,
    required this.child,
    required this.onTopButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    const double topBarH = 44.0;
    const double bottomBarH = 32.0;
    const double leftBarW = 44.0;
    const double rightBarW = 44.0;

    return Stack(
      children: [
        Positioned(
          left: leftBarW,
          right: rightBarW,
          top: topBarH,
          bottom: bottomBarH,
          child: Container(
            color: Colors.black,
            child: child,
          ),
        ),
        Positioned(
          left: leftBarW,
          right: rightBarW,
          top: 0.0,
          height: topBarH,
          child: TopBottomButtonRow(
            isTop: true,
            onButtonPressed: onTopButtonPressed,
          ),
        ),
        Positioned(
          left: leftBarW,
          right: rightBarW,
          bottom: 0.0,
          height: bottomBarH,
          child: const TopBottomButtonRow(isTop: false),
        ),
        Positioned(
          left: 0.0,
          top: topBarH,
          bottom: bottomBarH,
          width: leftBarW,
          child: const LeftSideButtons(),
        ),
        Positioned(
          right: 0.0,
          top: topBarH,
          bottom: bottomBarH,
          width: rightBarW,
          child: const RightSideButtons(),
        ),
      ],
    );
  }
}

class TopBottomButtonRow extends StatelessWidget {
  final bool isTop;
  final ValueChanged<int>? onButtonPressed;

  const TopBottomButtonRow({
    super.key,
    required this.isTop,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2F2F2F),
      padding: EdgeInsets.symmetric(
        horizontal: 8.0,
        vertical: isTop ? 6.0 : 3.0,
      ),
      child: Row(
        children: List.generate(6, (i) {
          return Expanded(
            child: Align(
              alignment: Alignment.center,
              child: _FrameButton(
                size: 28.0,
                kind: FrameButtonKind.normal,
                onTap: isTop ? () => onButtonPressed?.call(i) : null,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class LeftSideButtons extends StatelessWidget {
  const LeftSideButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2F2F2F),
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 10.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const int totalControls = 8;

          final controls = <Widget>[
            const RockerButton(width: 34.0, height: 72.0, neutralText: 'BRT'),
            const RockerButton(width: 34.0, height: 72.0, neutralText: 'HDG'),
            for (int i = 0; i < 6; i++)
              const _FrameButton(size: 28.0, kind: FrameButtonKind.normal),
          ];

          return Column(
            children: [
              const Spacer(),
              for (int i = 0; i < totalControls; i++) ...[
                controls[i],
                const Spacer(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class RightSideButtons extends StatelessWidget {
  const RightSideButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2F2F2F),
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 10.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const int totalControls = 8;

          final controls = <Widget>[
            const _Knob(size: 30.0),
            const RockerButton(width: 34.0, height: 72.0, neutralText: 'CRS'),
            for (int i = 0; i < 6; i++)
              const _FrameButton(size: 28.0, kind: FrameButtonKind.normal),
          ];

          return Column(
            children: [
              const Spacer(),
              for (int i = 0; i < totalControls; i++) ...[
                controls[i],
                const Spacer(),
              ],
            ],
          );
        },
      ),
    );
  }
}

enum FrameButtonKind { normal, gray }

class _FrameButton extends StatelessWidget {
  final double size;
  final FrameButtonKind kind;
  final VoidCallback? onTap;

  const _FrameButton({
    required this.size,
    required this.kind,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color base = (kind == FrameButtonKind.gray)
        ? const Color(0xFF6A6A6A)
        : const Color(0xFF4A4A4A);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4.0),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(4.0),
            border: Border.all(color: const Color(0xFF1F1F1F), width: 1.0),
            boxShadow: const [
              BoxShadow(blurRadius: 2.0, offset: Offset(0.0, 1.0)),
            ],
          ),
          child: Center(
            child: Container(
              width: 10.0,
              height: 10.0,
              decoration: BoxDecoration(
                color: const Color(0xFFBFBFBF),
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RockerButton extends StatelessWidget {
  final double width;
  final double height;

  final String neutralText;
  final VoidCallback? onTopPressed;
  final VoidCallback? onBottomPressed;

  const RockerButton({
    super.key,
    required this.width,
    required this.height,
    this.neutralText = '',
    this.onTopPressed,
    this.onBottomPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF5F5F5F),
          borderRadius: BorderRadius.circular(6.0),
          border: Border.all(color: const Color(0xFF1F1F1F), width: 1.0),
          boxShadow: const [
            BoxShadow(blurRadius: 2.0, offset: Offset(0.0, 1.0)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.0),
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTopPressed,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF7A7A7A), Color(0xFF5F5F5F)],
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.keyboard_arrow_up,
                          size: 18.0,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  alignment: Alignment.center,
                  color: const Color(0xFF4A4A4A),
                  child: Text(
                    neutralText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBottomPressed,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF5A5A5A), Color(0xFF3F3F3F)],
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 18.0,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Knob extends StatelessWidget {
  final double size;
  const _Knob({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF5A5A5A),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF1F1F1F), width: 1.0),
        boxShadow: const [
          BoxShadow(blurRadius: 2.0, offset: Offset(0.0, 1.0)),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.55,
          height: 2.0,
          color: const Color(0xFFD0D0D0),
        ),
      ),
    );
  }
}

/// =========================
/// PFD (placeholders)
/// =========================

class TopSoftKeyLabels extends StatelessWidget {
  final List<String> labels;
  final List<Color> colors;
  final int activeIndex;

  const TopSoftKeyLabels({
    super.key,
    required this.labels,
    required this.colors,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(6, (i) {
        return Expanded(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 28.0),
              padding: const EdgeInsets.symmetric(vertical: 1.0),
              decoration: (i == activeIndex && labels[i].isNotEmpty)
                  ? BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      border: Border.all(color: colors[i], width: 1.2),
                      borderRadius: BorderRadius.circular(3.0),
                    )
                  : null,
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w600,
                  color: colors[i],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class BottomSoftKeyLabels extends StatelessWidget {
  final List<String> labels;
  const BottomSoftKeyLabels({super.key, required this.labels});

  @override
  Widget build(BuildContext context) {
    const Color green = Color(0xFF00FF6A);

    return Row(
      children: List.generate(6, (i) {
        return Expanded(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 28.0),
              padding: const EdgeInsets.symmetric(vertical: 1.0),
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w600,
                  color: green,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class CockpitDisplay extends StatelessWidget {
  final int activeTopSoftKey;

  const CockpitDisplay({
    super.key,
    required this.activeTopSoftKey,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final double w = c.maxWidth;
        final double h = c.maxHeight;

        final double gaugeSize = (w * 0.28).clamp(70.0, 140.0);
        final double horizonSize = (w * 0.46).clamp(120.0, 220.0);
        final double hsiSize = (w * 0.58).clamp(150.0, 260.0);

        return Stack(
          children: [
            Positioned(
              left: 0.0,
              right: 0.0,
              top: 4.0,
              height: 16.0,
              child: TopSoftKeyLabels(
                labels: const ['FD', 'EGI', 'VOR', 'TCN', 'ILS', ''],
                colors: const [
                  Color(0xFF00FF6A),
                  Color(0xFF00E5FF),
                  Color(0xFFFF00FF),
                  Color(0xFFFFFF00),
                  Color(0xFFFFFFFF),
                  Color(0xFF888888),
                ],
                activeIndex: activeTopSoftKey,
              ),
            ),
            Positioned(
              left: 14.0,
              top: 46.0,
              width: gaugeSize,
              height: gaugeSize,
              child: const GaugePlaceholder(label: 'GAUGE'),
            ),
            Positioned(
              right: 14.0,
              top: 46.0,
              width: gaugeSize,
              height: gaugeSize,
              child: const GaugePlaceholder(label: 'GAUGE'),
            ),
            Positioned(
              left: 14.0,
              top: (h * 0.40).clamp(120.0, 220.0),
              width: gaugeSize,
              height: gaugeSize,
              child: const GaugePlaceholder(label: 'GAUGE'),
            ),
            Positioned(
              right: 14.0,
              top: (h * 0.40).clamp(120.0, 220.0),
              width: gaugeSize,
              height: gaugeSize,
              child: const GaugePlaceholder(label: 'GAUGE'),
            ),
            Positioned(
              left: (w - horizonSize) / 2.0,
              top: (h * 0.20).clamp(40.0, 120.0),
              width: horizonSize,
              height: horizonSize,
              child: const HorizonPlaceholder(),
            ),
            Positioned(
              left: 0.0,
              right: 0.0,
              bottom: 6.0,
              height: 16.0,
              child: BottomSoftKeyLabels(
                labels: const ['MENU', 'HUD', 'HSD', '', '', ''],
              ),
            ),
            Positioned(
              left: (w - hsiSize) / 2.0,
              bottom: 26.0,
              width: hsiSize,
              height: hsiSize,
              child: const HsiPlaceholder(),
            ),
          ],
        );
      },
    );
  }
}

class GaugePlaceholder extends StatelessWidget {
  final String label;
  const GaugePlaceholder({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0B0B0B),
        border: Border.all(color: Colors.white, width: 2.0),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 12.0, color: Colors.white70),
        ),
      ),
    );
  }
}

class HorizonPlaceholder extends StatelessWidget {
  const HorizonPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0B0B0B),
        border: Border.all(color: Colors.white, width: 2.0),
      ),
      child: const Center(
        child: Text('HORIZON', style: TextStyle(color: Colors.white70)),
      ),
    );
  }
}

class HsiPlaceholder extends StatelessWidget {
  const HsiPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0B0B0B),
        border: Border.all(color: Colors.white, width: 2.0),
      ),
      child: const Center(
        child: Text('HSI / COMPASS', style: TextStyle(color: Colors.white70)),
      ),
    );
  }
}

/// =========================
/// PANEL INFERIOR: THROTTLES + FLAPS + GEAR
/// =========================

class ThrottlePanelExternal extends StatelessWidget {
  final bool linked;
  final VoidCallback onToggleLinked;

  final double leftValue;
  final double rightValue;
  final ValueChanged<double> onLeftChanged;
  final ValueChanged<double> onRightChanged;

  final FlapsPos flaps;
  final ValueChanged<FlapsPos> onFlapsChanged;

  final GearPos gear;
  final ValueChanged<GearPos> onGearChanged;

  const ThrottlePanelExternal({
    super.key,
    required this.linked,
    required this.onToggleLinked,
    required this.leftValue,
    required this.rightValue,
    required this.onLeftChanged,
    required this.onRightChanged,
    required this.flaps,
    required this.onFlapsChanged,
    required this.gear,
    required this.onGearChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      child: Row(
        children: [
          // Texto + LINK
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'ENGINE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              _LinkToggle(
                linked: linked,
                onTap: onToggleLinked,
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Throttles (tipo palanca)
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ThrottleLever(
                    label: 'L',
                    value: leftValue,
                    onChanged: onLeftChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ThrottleLever(
                    label: 'R',
                    value: rightValue,
                    onChanged: onRightChanged,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Flaps
          SizedBox(
            width: 90,
            child: FlapsLever(
              value: flaps,
              onChanged: onFlapsChanged,
            ),
          ),

          const SizedBox(width: 10),

          // Gear
          SizedBox(
            width: 90,
            child: GearLever(
              value: gear,
              onChanged: onGearChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkToggle extends StatelessWidget {
  final bool linked;
  final VoidCallback onTap;

  const _LinkToggle({
    required this.linked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color border = linked ? const Color(0xFF00FF6A) : Colors.white24;
    final Color fill = linked ? const Color(0xFF103018) : const Color(0xFF151515);
    final Color text = linked ? const Color(0xFF00FF6A) : Colors.white60;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Text(
            linked ? 'LINK ON' : 'LINK OFF',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: text,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}

/// =========================
/// THROTTLE LEVER (0..100) con muesca MIL al 90%
/// =========================

class ThrottleLever extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const ThrottleLever({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  double _valueFromDy(double dy, double height, double topInset, double bottomInset) {
    final usable = (height - topInset - bottomInset).clamp(1.0, height);
    final y = (dy - topInset).clamp(0.0, usable);
    final t = 1.0 - (y / usable); // arriba=100
    return (t * 100.0).clamp(0.0, 100.0);
  }

  @override
  Widget build(BuildContext context) {
    const double milValue = 90.0;
    const Color milColor = Color(0xFFFFF59D);

    const double topInset = 14.0;
    const double bottomInset = 14.0;

    const double trackW = 18.0;
    const double handleW = 62.0;
    const double handleH = 26.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      child: Column(
        children: [
          // ✅ CABECERA FIJA (NO CRECE) -> evita overflow
          SizedBox(
            height: 40, // antes ocupaba más por los SizedBox sueltos
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF00FF6A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${value.toStringAsFixed(0)}%',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // ✅ TODO el resto para la palanca
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final h = c.maxHeight;
                final usable = (h - topInset - bottomInset).clamp(1.0, h);

                final t = (value / 100.0).clamp(0.0, 1.0);
                final handleY = topInset + (1.0 - t) * usable;

                final milT = (milValue / 100.0);
                final milY = topInset + (1.0 - milT) * usable;

                final fillTop = handleY;
                final fillH = (topInset + usable - fillTop).clamp(0.0, topInset + usable);

                return GestureDetector(
                  onTapDown: (d) => onChanged(
                    _valueFromDy(d.localPosition.dy, h, topInset, bottomInset),
                  ),
                  onPanUpdate: (d) => onChanged(
                    _valueFromDy(d.localPosition.dy, h, topInset, bottomInset),
                  ),
                  child: Stack(
                    clipBehavior: Clip.hardEdge, // ✅ evita dibujar fuera
                    children: [
                      // Track
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.center,
                          child: Container(
                            width: trackW,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B2B2B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white24, width: 1),
                            ),
                          ),
                        ),
                      ),

                      // Barra de potencia
                      Positioned(
                        left: 0,
                        right: 0,
                        top: fillTop,
                        child: Center(
                          child: Container(
                            width: trackW - 4,
                            height: fillH,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00FF6A),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      // Detents decor
                      Positioned.fill(
                        child: Column(
                          children: const [
                            _Detent(),
                            Spacer(),
                            _Detent(),
                            Spacer(),
                            _Detent(),
                          ],
                        ),
                      ),

                      // MIL notch + texto
                      Positioned(
                        top: (milY - 6).clamp(0.0, h - 12),
                        right: 0,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            _MilNotch(),
                            SizedBox(width: 4),
                            Text(
                              'MIL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: milColor,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Handle
                      Positioned(
                        left: 0,
                        right: 0,
                        top: (handleY - (handleH / 2)).clamp(0.0, h - handleH),
                        child: Center(
                          child: Container(
                            width: handleW,
                            height: handleH,
                            decoration: BoxDecoration(
                              color: const Color(0xFF8A8A8A),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: const Color(0xFF101010), width: 1.2),
                              boxShadow: const [
                                BoxShadow(blurRadius: 3, offset: Offset(0, 2)),
                              ],
                            ),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0E0E0),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 18,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0E0E0),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


class _Detent extends StatelessWidget {
  const _Detent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 22,
        height: 2,
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _MilNotch extends StatelessWidget {
  const _MilNotch();

  @override
  Widget build(BuildContext context) {
    const Color milColor = Color(0xFFFFF59D);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: milColor,
        borderRadius: BorderRadius.circular(2),
      ),
      child: const SizedBox(width: 10, height: 3),
    );
  }
}

/// =========================
/// FLAPS LEVER (0 / MID / FULL)
/// =========================

class FlapsLever extends StatelessWidget {
  final FlapsPos value;
  final ValueChanged<FlapsPos> onChanged;

  const FlapsLever({
    super.key,
    required this.value,
    required this.onChanged,
  });

  int get _index => switch (value) {
        FlapsPos.zero => 0,
        FlapsPos.mid => 1,
        FlapsPos.full => 2,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      child: Column(
        children: [
          const Text(
            'FLAPS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white70,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _FlapsTrack(
              index: _index,
              onIndexChanged: (i) {
                onChanged(
                  i == 0
                      ? FlapsPos.zero
                      : (i == 1 ? FlapsPos.mid : FlapsPos.full),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            switch (value) {
              FlapsPos.zero => '0',
              FlapsPos.mid => 'MID',
              FlapsPos.full => 'FULL',
            },
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF00FF6A),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlapsTrack extends StatelessWidget {
  final int index; // 0,1,2
  final ValueChanged<int> onIndexChanged;

  const _FlapsTrack({
    required this.index,
    required this.onIndexChanged,
  });

  int _nearestIndex(double dy, double h) {
    final double y = (dy / h).clamp(0.0, 1.0);
    final double inv = 1.0 - y; // arriba -> full
    if (inv > 2 / 3) return 2;
    if (inv > 1 / 3) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        return GestureDetector(
          onTapDown: (d) {
            onIndexChanged(_nearestIndex(d.localPosition.dy, c.maxHeight));
          },
          onPanUpdate: (d) {
            final i = _nearestIndex(d.localPosition.dy, c.maxHeight);
            if (i != index) onIndexChanged(i);
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2B2B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Column(
                  children: const [
                    _FlapDetent(),
                    Spacer(),
                    _FlapDetent(),
                    Spacer(),
                    _FlapDetent(),
                  ],
                ),
              ),
              Positioned.fill(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  alignment: _alignFor(index),
                  child: Container(
                    width: 34,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A6A6A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF1F1F1F),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(blurRadius: 2, offset: Offset(0, 1)),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 14,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFBFBF),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Alignment _alignFor(int index) {
    if (index == 2) return const Alignment(0.0, -1.0); // FULL
    if (index == 1) return const Alignment(0.0, 0.0); // MID
    return const Alignment(0.0, 1.0); // 0
  }
}

class _FlapDetent extends StatelessWidget {
  const _FlapDetent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 22,
        height: 2,
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// =========================
/// GEAR LEVER (UP / DOWN)
/// =========================

class GearLever extends StatelessWidget {
  final GearPos value;
  final ValueChanged<GearPos> onChanged;

  const GearLever({
    super.key,
    required this.value,
    required this.onChanged,
  });

  int get _index => (value == GearPos.up) ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = (value == GearPos.down)
        ? const Color(0xFF00FF6A)
        : const Color(0xFFFF5252);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      child: Column(
        children: [
          const Text(
            'GEAR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white70,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _GearTrack(
              index: _index,
              onIndexChanged: (i) => onChanged(i == 1 ? GearPos.up : GearPos.down),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (value == GearPos.up) ? 'UP' : 'DOWN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: statusColor,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

class _GearTrack extends StatelessWidget {
  final int index; // 0=DOWN, 1=UP
  final ValueChanged<int> onIndexChanged;

  const _GearTrack({
    required this.index,
    required this.onIndexChanged,
  });

  int _nearestIndex(double dy, double h) {
    final double y = (dy / h).clamp(0.0, 1.0);
    final double inv = 1.0 - y; // arriba = UP
    return (inv > 0.5) ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        return GestureDetector(
          onTapDown: (d) => onIndexChanged(_nearestIndex(d.localPosition.dy, c.maxHeight)),
          onPanUpdate: (d) {
            final i = _nearestIndex(d.localPosition.dy, c.maxHeight);
            if (i != index) onIndexChanged(i);
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2B2B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Column(
                  children: const [
                    _GearDetent(),
                    Spacer(),
                    _GearDetent(),
                  ],
                ),
              ),
              Positioned.fill(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  alignment: (index == 1)
                      ? const Alignment(0.0, -1.0) // UP
                      : const Alignment(0.0, 1.0), // DOWN
                  child: Container(
                    width: 34,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A6A6A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF1F1F1F),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(blurRadius: 2, offset: Offset(0, 1)),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 14,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFBFBF),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GearDetent extends StatelessWidget {
  const _GearDetent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 22,
        height: 2,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
