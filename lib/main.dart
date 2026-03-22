import 'package:flutter/material.dart';
import 'ring_chart.dart';

void main() => runApp(const RingChartDemoApp());

class RingChartDemoApp extends StatelessWidget {
  const RingChartDemoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ring Chart Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({Key? key}) : super(key: key);
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final _ctrl = RingChartController();
  String _tapInfo = 'Tap a segment';

  static const _base = [
    RingChartSegment(value: 36, color: Color(0xFF8E24AA), label: 'Purple'),
    RingChartSegment(value: 22, color: Color(0xFFFF9800), label: 'Orange'),
    RingChartSegment(value: 18, color: Color(0xFF2196F3), label: 'Blue'),
    RingChartSegment(value: 14, color: Color(0xFF00C48C), label: 'Teal'),
    RingChartSegment(value: 10, color: Color(0xFFEF5350), label: 'Red'),
  ];

  static const _image1 = [
    RingChartSegment(value: 70, color: Color(0xFF42A5F5), label: '70%'),
    RingChartSegment(value: 20, color: Color(0xFFFFB300), label: '20%'),
    RingChartSegment(value: 10, color: Color(0xFF42A5F5)),
  ];

  static const _image2 = [
    RingChartSegment(value: 60, color: Color(0xFF42A5F5), label: 'EB 60 %'),
    RingChartSegment(value: 30, color: Color(0xFF388E3C), label: 'DG 30 %'),
    RingChartSegment(value: 10, color: Color(0xFFFFB300), label: 'Downtime 10%'),
  ];

  static final _gradient = [
    RingChartSegment(
      value: 40,
      color: const Color(0xFF7C4DFF),
      gradient: const SweepGradient(colors: [Color(0xFF7C4DFF), Color(0xFFE040FB)]),
      label: 'Violet',
    ),
    RingChartSegment(
      value: 30,
      color: const Color(0xFF00BFA5),
      gradient: const SweepGradient(colors: [Color(0xFF00BFA5), Color(0xFF64FFDA)]),
      label: 'Teal',
    ),
    RingChartSegment(
      value: 20,
      color: const Color(0xFFFF6D00),
      gradient: const SweepGradient(colors: [Color(0xFFFF6D00), Color(0xFFFFD740)]),
      label: 'Orange',
    ),
    RingChartSegment(
      value: 10,
      color: const Color(0xFFD50000),
      gradient: const SweepGradient(colors: [Color(0xFFD50000), Color(0xFFFF6E40)]),
      label: 'Red',
    ),
  ];

  static final _exploded = [
    RingChartSegment(value: 40, color: const Color(0xFF3F51B5), label: 'Big', explodeOffset: 14),
    RingChartSegment(value: 25, color: const Color(0xFF009688), label: 'Med'),
    RingChartSegment(value: 20, color: const Color(0xFFFFC107), label: 'Small'),
    RingChartSegment(value: 15, color: const Color(0xFFF44336), label: 'Tiny'),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ring Chart Pro — All Features')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        children: [

          _section('1 · Image 1 match — Rounded caps, straight connectors', RingChart(
            segments: _image1,
            size: 220,
            strokeWidth: 42,
            gapSize: 5,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.straight,
            animate: true,
            center: Column(mainAxisSize: MainAxisSize.min, children: const [
              Text('Total Meters', style: TextStyle(fontSize: 13, color: Colors.black54)),
              Text('100', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            ]),
          )),

          _section('2 · Image 2 match — Flat caps, thick ring, tight gaps', RingChart(
            segments: _image2,
            size: 230,
            strokeWidth: 52,
            gapSize: 2.5,
            capStyle: RingCapStyle.flat,
            connectorStyle: RingConnectorStyle.straight,
            animate: true,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
          )),

          _section('3 · Touch + Tap callback + Tooltip', Column(children: [
            Text(_tapInfo, style: const TextStyle(fontSize: 13, color: Colors.indigo, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            RingChart(
              segments: _base,
              size: 220,
              strokeWidth: 28,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.elbow,
              showTooltip: true,
              animate: true,
              onSegmentTap: (i, seg) {
                final total = _base.fold<double>(0.0, (p, e) => p + e.value);
                final pct = total > 0 ? seg.value / total * 100 : 0.0;
                setState(() {
                  _tapInfo = 'Tapped: ${seg.label}  •  ${pct.toStringAsFixed(1)}%';
                });
              },
              centerText: 'Tap Me',
            ),
          ])),

          _section('4 · Highlight on tap via Controller', Column(children: [
            RingChart(
              segments: _base,
              size: 220,
              strokeWidth: 28,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.elbow,
              controller: _ctrl,
              animate: true,
              highlightScale: 1.12,
              centerText: 'Highlight',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: List.generate(_base.length, (i) => ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _base[i].color, foregroundColor: Colors.white),
                onPressed: () => _ctrl.setHighlight(_ctrl.highlightedIndex == i ? null : i),
                child: Text(_base[i].label ?? '$i'),
              )),
            ),
          ])),

          _section('5 · Gradient segments + shadows', RingChart(
            segments: _gradient,
            size: 230,
            strokeWidth: 30,
            gapSize: 8,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.elbow,
            drawShadows: true,
            animate: true,
            centerText: '∞',
            centerTextStyle: const TextStyle(fontSize: 30, color: Colors.deepPurple),
          )),

          _section('6 · Exploded segments + pie type', RingChart(
            segments: _exploded,
            size: 230,
            strokeWidth: 28,
            gapSize: 6,
            chartType: RingChartType.pie,
            capStyle: RingCapStyle.flat,
            connectorStyle: RingConnectorStyle.none,
            showLabels: false,
            animate: true,
          )),

          _section('7 · Legend + labelFormatter (show %)', RingChart(
            segments: _base,
            size: 200,
            strokeWidth: 26,
            gapSize: 8,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.elbow,
            showLegend: true,
            labelFormatter: (val, pct) => '${pct.toStringAsFixed(0)}%',
            animate: true,
          )),

          _section('8 · Curved text (clockwise + counter)', Column(children: [
            RingChart(
              segments: _base,
              size: 230,
              strokeWidth: 26,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.none,
              showLabels: false,
              curvedText: 'RING CHART PRO',
              curvedTextStyle: const TextStyle(fontSize: 11, color: Colors.black54, letterSpacing: 0.5),
              curvedTextClockwise: true,
              centerText: '↻ CW',
              centerTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            RingChart(
              segments: _base,
              size: 230,
              strokeWidth: 26,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.none,
              showLabels: false,
              curvedText: 'RING CHART PRO',
              curvedTextStyle: const TextStyle(fontSize: 11, color: Colors.black54, letterSpacing: 0.5),
              curvedTextClockwise: false,
              centerText: '↺ CCW',
              centerTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ])),

          _section('9 · Spin loop (spin → pause → spin)', RingChart(
            segments: _base,
            size: 220,
            strokeWidth: 26,
            gapSize: 8,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.none,
            showLabels: false,
            continuousRotation: true,
            spinDuration: const Duration(milliseconds: 1800),
            spinPauseDuration: const Duration(milliseconds: 1200),
            rotateSpeed: 1.0,
            animate: false,
            centerText: 'Spin\nLoop',
          )),

          _section('10 · CCW spin + colored arrows', RingChart(
            segments: _base,
            size: 220,
            strokeWidth: 26,
            gapSize: 8,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.elbow,
            showConnectorArrow: true,
            arrowColor: Colors.deepPurple,
            animate: true,
            continuousRotation: false,
            rotateDirection: RingRotateDirection.counterClockwise,
            centerText: '↺ CCW',
          )),

          _section('11 · Controller-driven manual rotation', Column(children: [
            RingChart(
              segments: _base,
              size: 220,
              strokeWidth: 26,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.none,
              showLabels: false,
              animate: false,
              controller: _ctrl,
              centerText: 'Manual\nRotate',
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              ElevatedButton.icon(
                onPressed: () => _ctrl.setRotation(_ctrl.rotation - 0.3),
                icon: const Icon(Icons.rotate_left),
                label: const Text('Left'),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => _ctrl.setRotation(_ctrl.rotation + 0.3),
                icon: const Icon(Icons.rotate_right),
                label: const Text('Right'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => _ctrl.setRotation(0),
                child: const Text('Reset'),
              ),
            ]),
          ])),

          _section('12 · Animation delay + reverse animation', Column(children: [
            RingChart(
              segments: _base,
              size: 200,
              strokeWidth: 26,
              gapSize: 8,
              capStyle: RingCapStyle.rounded,
              connectorStyle: RingConnectorStyle.none,
              showLabels: false,
              animate: true,
              animationDelay: const Duration(milliseconds: 500),
              animationDuration: const Duration(seconds: 2),
              animationCurve: Curves.elasticOut,
              centerText: 'Elastic\nDelay',
            ),
          ])),

          _section('13 · Per-segment gap + per-segment stroke width', RingChart(
            segments: const [
              RingChartSegment(value: 30, color: Color(0xFF7C4DFF), gapBefore: 12, strokeWidth: 16, label: '30'),
              RingChartSegment(value: 25, color: Color(0xFFFF6D00), gapBefore: 4, strokeWidth: 28, label: '25'),
              RingChartSegment(value: 20, color: Color(0xFF00BCD4), gapBefore: 8, strokeWidth: 38, label: '20'),
              RingChartSegment(value: 25, color: Color(0xFFE91E63), gapBefore: 16, strokeWidth: 22, label: '25'),
            ],
            size: 240,
            strokeWidth: 24,
            gapSize: 6,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.elbow,
            animate: true,
            centerText: 'Mixed',
          )),

          _section('14 · Custom arrow widget builder', RingChart(
            segments: _base,
            size: 240,
            strokeWidth: 26,
            gapSize: 8,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.elbow,
            showConnectorArrow: true,
            customArrowBuilder: (color, sz) => Icon(Icons.star, color: color, size: sz),
            animate: true,
            centerText: '★',
            centerTextStyle: const TextStyle(fontSize: 28),
          )),

          _section('15 · Thin ring + slow elastic draw', RingChart(
            segments: _base,
            size: 220,
            strokeWidth: 8,
            gapSize: 3,
            capStyle: RingCapStyle.rounded,
            connectorStyle: RingConnectorStyle.straight,
            animate: true,
            animationDuration: const Duration(seconds: 3),
            animationCurve: Curves.easeInOutBack,
            centerText: 'Thin',
          )),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 48),
      child: Column(children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(child: child),
      ]),
    );
  }
}
