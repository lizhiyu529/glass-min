import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

// =============================================================================
// Minimal Liquid Glass demo.
//
// Only five things: drag, slider, switch, bottom tab bar, top-right menu.
// White background, one screen, no assets, no images, no video, no webview.
//
// Performance notes:
//  * Every glass surface is GlassQuality.standard — the single-pass
//    lightweight shader. premium is the multi-pass pipeline that captures a
//    backdrop texture per widget per frame; that is what made the original
//    example crawl.
//  * initialize(warmUpMode: never) skips preloading the premium shaders, so
//    startup does not pay for shaders we never use.
//  * No AdaptiveLiquidGlassLayer wrapping the whole screen. One layer over a
//    white background buys nothing and costs a full-screen capture.
// =============================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(
    enablePerformanceMonitor: false,
    warmUpMode: GlassWarmUpMode.never,
  );
  runApp(LiquidGlassWidgets.wrap(child: const GlassMinApp()));
}

// A single shared settings object. Creating one per widget would be fine, but
// sharing keeps the shader uniform values identical and avoids rebuild churn.
const _settings = LiquidGlassSettings(
  thickness: 22,
  blur: 4,
  refractiveIndex: 1.5,
  lightIntensity: 0.5,
  chromaticAberration: 0.01,
  saturation: 1.4,
);

class GlassMinApp extends StatelessWidget {
  const GlassMinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Glass Min',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(brightness: Brightness.light),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  // Slider / switch state lives here so the tab body can rebuild cheaply.
  double _slider = 0.4;
  bool _switchOn = true;

  // Drag state: a card the user can throw around the screen.
  Offset _dragPos = const Offset(0, 0);

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      backgroundColor: Colors.white,
      // No background widget: the scaffold paints backgroundColor and nothing
      // else. Sampling a plain white backdrop costs a texture read for zero
      // visual gain.
      statusBarStyle: GlassStatusBarStyle.dark,
      edgeFade: false,
      appBar: GlassAppBar(
        title: const Text(
          'Glass Min',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: CupertinoColors.black,
            letterSpacing: -0.4,
          ),
        ),
        centerTitle: true,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        // ── TOP-RIGHT MENU ────────────────────────────────────────────────
        actions: [_TopRightMenu()],
      ),
      bottomBar: GlassTabBar.bottom(
        tabs: _tabs,
        selectedIndex: _tab,
        onTabSelected: (i) => setState(() => _tab = i),
        // standard, not premium: the tab bar is always on screen and its
        // indicator animates on every tap.
        quality: GlassQuality.standard,
        settings: _settings,
        selectedIconColor: CupertinoColors.activeBlue,
        unselectedIconColor: CupertinoColors.systemGrey,
        iconSize: 26,
        labelFontSize: 10,
        iconLabelSpacing: 2,
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _DragTab(
            position: _dragPos,
            onMoved: (p) => setState(() => _dragPos = p),
          ),
          _SliderTab(
            value: _slider,
            onChanged: (v) => setState(() => _slider = v),
          ),
          _SwitchTab(
            value: _switchOn,
            onChanged: (v) => setState(() => _switchOn = v),
          ),
        ],
      ),
    );
  }
}

const _tabs = [
  GlassTab(
    label: 'Drag',
    icon: Icon(CupertinoIcons.hand_draw),
    activeIcon: Icon(CupertinoIcons.hand_draw_fill),
  ),
  GlassTab(
    label: 'Slider',
    icon: Icon(CupertinoIcons.slider_horizontal_3),
    activeIcon: Icon(CupertinoIcons.slider_horizontal_3),
  ),
  GlassTab(
    label: 'Switch',
    icon: Icon(CupertinoIcons.circle),
    activeIcon: Icon(CupertinoIcons.circle_fill),
  ),
];

// =============================================================================
// Top-right menu — a circular glass button that morphs into a menu.
// =============================================================================

class _TopRightMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassMenu(
      menuWidth: 220,
      menuBorderRadius: 28,
      quality: GlassQuality.standard,
      settings: _settings,
      // Anchored to the trigger, expanding down-left so it stays on screen
      // from a top-right corner button.
      menuAlignment: GlassMenuAlignment.topRight,
      triggerBuilder: (context, toggleMenu) {
        return GlassButton(
          onTap: toggleMenu,
          width: 44,
          height: 44,
          shape: const LiquidOval(),
          quality: GlassQuality.standard,
          settings: _settings,
          // Standalone button: it needs its own layer to have a backdrop.
          useOwnLayer: true,
          icon: const Icon(
            CupertinoIcons.ellipsis,
            color: CupertinoColors.black,
            size: 22,
          ),
        );
      },
      items: [
        GlassMenuItem(
          title: 'Reload',
          icon: const Icon(CupertinoIcons.refresh),
          onTap: () {},
        ),
        GlassMenuItem(
          title: 'Share',
          icon: const Icon(CupertinoIcons.share),
          onTap: () {},
        ),
        const GlassMenuDivider(),
        GlassMenuItem(
          title: 'Settings',
          icon: const Icon(CupertinoIcons.gear),
          onTap: () {},
        ),
        GlassMenuItem(
          title: 'Delete',
          icon: const Icon(CupertinoIcons.trash),
          isDestructive: true,
          onTap: () {},
        ),
      ],
    );
  }
}

// =============================================================================
// Tab 1 — DRAG
//
// A glass card the user can drag. The card uses standard quality and its own
// layer; while dragging, the backdrop is a flat white area so the shader has
// almost nothing to sample.
// =============================================================================

class _DragTab extends StatelessWidget {
  const _DragTab({required this.position, required this.onMoved});

  final Offset position;
  final ValueChanged<Offset> onMoved;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double cardSize = 132;
        // Clamp so the card can never be dragged off-screen.
        final double maxX = constraints.maxWidth - cardSize - 24;
        final double maxY = constraints.maxHeight - cardSize - 120;
        final Offset clamped = Offset(
          position.dx.clamp(0.0, maxX < 0 ? 0.0 : maxX),
          position.dy.clamp(0.0, maxY < 0 ? 0.0 : maxY),
        );

        return Stack(
          children: [
            Positioned(
              left: 24,
              top: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Drag',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: CupertinoColors.black,
                      letterSpacing: -0.8,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '拖动这个卡片',
                    style: TextStyle(
                      fontSize: 15,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24 + clamped.dx,
              top: 110 + clamped.dy,
              child: GestureDetector(
                // GlassCard paints through a shader layer that does not take
                // part in hit testing, so deferToChild never fires. opaque
                // makes the whole card area draggable.
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (d) {
                  final Offset next = clamped + d.delta;
                  onMoved(
                    Offset(
                      next.dx.clamp(0.0, maxX < 0 ? 0.0 : maxX),
                      next.dy.clamp(0.0, maxY < 0 ? 0.0 : maxY),
                    ),
                  );
                },
                child: GlassCard(
                  width: cardSize,
                  height: cardSize,
                  quality: GlassQuality.standard,
                  settings: _settings,
                  useOwnLayer: true,
                  shape: const LiquidRoundedSuperellipse(borderRadius: 32),
                  padding: EdgeInsets.zero,
                  child: const Center(
                    child: Icon(
                      CupertinoIcons.hand_draw_fill,
                      size: 36,
                      color: CupertinoColors.black,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// =============================================================================
// Tab 2 — SLIDER
// =============================================================================

class _SliderTab extends StatelessWidget {
  const _SliderTab({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      children: [
        const Text(
          'Slider',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: CupertinoColors.black,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '滑块',
          style: TextStyle(fontSize: 15, color: CupertinoColors.systemGrey),
        ),
        const SizedBox(height: 40),
        GlassSlider(
          value: value,
          onChanged: onChanged,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          label: 'Volume',
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '${(value * 100).round()}%',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.black,
            ),
          ),
        ),
        const SizedBox(height: 40),
        GlassSlider(
          value: value,
          onChanged: onChanged,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          activeColor: CupertinoColors.activeBlue,
          thumbColor: CupertinoColors.white,
          label: 'Tinted',
        ),
        const SizedBox(height: 40),
        // Discrete: snaps to 5 stops.
        GlassSlider(
          value: value,
          onChanged: onChanged,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          divisions: 5,
          label: 'Discrete',
        ),
      ],
    );
  }
}

// =============================================================================
// Tab 3 — SWITCH
// =============================================================================

class _SwitchTab extends StatelessWidget {
  const _SwitchTab({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      children: [
        const Text(
          'Switch',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: CupertinoColors.black,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '开关',
          style: TextStyle(fontSize: 15, color: CupertinoColors.systemGrey),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Wi-Fi',
              style: TextStyle(fontSize: 17, color: CupertinoColors.black),
            ),
            GlassSwitch(
              value: value,
              onChanged: onChanged,
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
              activeColor: CupertinoColors.activeGreen,
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Bluetooth',
              style: TextStyle(fontSize: 17, color: CupertinoColors.black),
            ),
            GlassSwitch(
              value: !value,
              onChanged: (_) => onChanged(!value),
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
              activeColor: CupertinoColors.activeBlue,
            ),
          ],
        ),
      ],
    );
  }
}
