import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

// =============================================================================
// Liquid Glass demo — white minimal.
//
// Tabs: Drag / Controls / Lists / Input / Overlays
// Every glass surface is GlassQuality.standard (single-pass shader).
// =============================================================================

const _settings = LiquidGlassSettings(
  thickness: 22,
  blur: 4,
  refractiveIndex: 1.5,
  lightIntensity: 0.5,
  chromaticAberration: 0.01,
  saturation: 1.4,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge: draw behind the status bar and the navigation bar, and make
  // both transparent. Without this Android paints a black nav bar strip and
  // the app stops below the status bar.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  await LiquidGlassWidgets.initialize(
    enablePerformanceMonitor: false,
    warmUpMode: GlassWarmUpMode.never,
  );
  runApp(LiquidGlassWidgets.wrap(child: const GlassMinApp()));
}

class GlassMinApp extends StatelessWidget {
  const GlassMinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Liquid Glass',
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
  double _slider = 0.4;
  bool _switchA = true;
  bool _switchB = false;
  int _segment = 0;
  Offset _dragPos = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      backgroundColor: Colors.white,
      statusBarStyle: GlassStatusBarStyle.dark,
      edgeFade: false,
      appBar: GlassAppBar(
        title: const Text(
          'Liquid Glass',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: CupertinoColors.black,
            letterSpacing: -0.4,
          ),
        ),
        centerTitle: true,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        actions: const [_TopRightMenu()],
      ),
      bottomBar: GlassTabBar.bottom(
        tabs: _tabs,
        selectedIndex: _tab,
        onTabSelected: (i) => setState(() => _tab = i),
        quality: GlassQuality.standard,
        settings: _settings,
        selectedIconColor: CupertinoColors.activeBlue,
        unselectedIconColor: CupertinoColors.systemGrey,
        iconSize: 24,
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
          _ControlsTab(
            slider: _slider,
            onSlider: (v) => setState(() => _slider = v),
            switchA: _switchA,
            onSwitchA: (v) => setState(() => _switchA = v),
            switchB: _switchB,
            onSwitchB: (v) => setState(() => _switchB = v),
            segment: _segment,
            onSegment: (i) => setState(() => _segment = i),
          ),
          const _ListsTab(),
          const _InputTab(),
          const _OverlaysTab(),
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
    label: 'Controls',
    icon: Icon(CupertinoIcons.slider_horizontal_3),
    activeIcon: Icon(CupertinoIcons.slider_horizontal_3),
  ),
  GlassTab(
    label: 'Lists',
    icon: Icon(CupertinoIcons.list_bullet),
    activeIcon: Icon(CupertinoIcons.list_bullet),
  ),
  GlassTab(
    label: 'Input',
    icon: Icon(CupertinoIcons.pencil),
    activeIcon: Icon(CupertinoIcons.pencil),
  ),
  GlassTab(
    label: 'Overlays',
    icon: Icon(CupertinoIcons.square_on_square),
    activeIcon: Icon(CupertinoIcons.square_on_square),
  ),
];

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: CupertinoColors.black,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style:
              const TextStyle(fontSize: 15, color: CupertinoColors.systemGrey),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: CupertinoColors.systemGrey,
        letterSpacing: 0.3,
      ),
    );
  }
}

Text _label(String s, {double size = 17, FontWeight w = FontWeight.w400}) {
  return Text(
    s,
    style: TextStyle(fontSize: size, fontWeight: w, color: CupertinoColors.black),
  );
}

Text _sub(String s) {
  return Text(
    s,
    style: const TextStyle(fontSize: 13, color: CupertinoColors.systemGrey),
  );
}

// =============================================================================
// Top-right menu
// =============================================================================

class _TopRightMenu extends StatelessWidget {
  const _TopRightMenu();

  @override
  Widget build(BuildContext context) {
    return GlassMenu(
      menuWidth: 220,
      menuBorderRadius: 28,
      quality: GlassQuality.standard,
      settings: _settings,
      menuAlignment: GlassMenuAlignment.topRight,
      triggerBuilder: (context, toggleMenu) {
        return GlassButton(
          onTap: toggleMenu,
          width: 44,
          height: 44,
          shape: const LiquidOval(),
          quality: GlassQuality.standard,
          settings: _settings,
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
// Tab 0 — Drag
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
        final double maxX = constraints.maxWidth - cardSize - 24;
        final double maxY = constraints.maxHeight - cardSize - 140;
        Offset clampTo(Offset o) => Offset(
              o.dx.clamp(0.0, maxX < 0 ? 0.0 : maxX),
              o.dy.clamp(0.0, maxY < 0 ? 0.0 : maxY),
            );
        final Offset pos = clampTo(position);

        return Stack(
          children: [
            const Positioned(
              left: 24,
              top: 24,
              right: 24,
              child: _Heading('Drag', '拖动这个卡片'),
            ),
            Positioned(
              left: 24 + pos.dx,
              top: 110 + pos.dy,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (d) => onMoved(clampTo(pos + d.delta)),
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
// Tab 1 — Controls
// =============================================================================

class _ControlsTab extends StatelessWidget {
  const _ControlsTab({
    required this.slider,
    required this.onSlider,
    required this.switchA,
    required this.onSwitchA,
    required this.switchB,
    required this.onSwitchB,
    required this.segment,
    required this.onSegment,
  });

  final double slider;
  final ValueChanged<double> onSlider;
  final bool switchA;
  final ValueChanged<bool> onSwitchA;
  final bool switchB;
  final ValueChanged<bool> onSwitchB;
  final int segment;
  final ValueChanged<int> onSegment;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
      children: [
        const _Heading('Controls', '按钮 / 分段 / 滑块 / 开关'),
        const SizedBox(height: 32),

        const _SectionLabel('GlassButton / GlassIconButton'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GlassButton(
              icon: const Icon(CupertinoIcons.heart),
              onTap: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
            ),
            GlassButton(
              icon: const Icon(CupertinoIcons.star),
              onTap: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
              shape: const LiquidRoundedRectangle(borderRadius: 18),
            ),
            GlassIconButton(
              icon: const Icon(CupertinoIcons.plus),
              onPressed: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: GlassButton.custom(
            onTap: () {},
            width: 170,
            height: 46,
            shape: const LiquidRoundedRectangle(borderRadius: 23),
            quality: GlassQuality.standard,
            settings: _settings,
            useOwnLayer: true,
            child: const Text(
              'Custom Button',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black,
              ),
            ),
          ),
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassButtonGroup'),
        const SizedBox(height: 12),
        Center(
          child: GlassButtonGroup.icons(
            quality: GlassQuality.standard,
            settings: _settings,
            useOwnLayer: true,
            items: [
              GlassButtonGroupItem(
                icon: const Icon(CupertinoIcons.bold),
                onTap: () {},
              ),
              GlassButtonGroupItem(
                icon: const Icon(CupertinoIcons.italic),
                onTap: () {},
              ),
              GlassButtonGroupItem(
                icon: const Icon(CupertinoIcons.underline),
                onTap: () {},
              ),
              GlassButtonGroupItem(
                icon: const Icon(CupertinoIcons.text_alignleft),
                onTap: () {},
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassChip / GlassBadge'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            GlassChip(
              label: 'Swift',
              selected: true,
              onTap: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
            ),
            GlassChip(
              label: 'Dart',
              onTap: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
            ),
            GlassChip(
              label: 'Rust',
              onTap: () {},
              onDeleted: () {},
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
            ),
            GlassBadge(
              count: 3,
              quality: GlassQuality.standard,
              child: GlassChip(
                label: 'Inbox',
                onTap: () {},
                quality: GlassQuality.standard,
                settings: _settings,
                useOwnLayer: true,
              ),
            ),
            GlassBadge.dot(
              quality: GlassQuality.standard,
              child: GlassChip(
                label: 'Live',
                onTap: () {},
                quality: GlassQuality.standard,
                settings: _settings,
                useOwnLayer: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassSegmentedControl'),
        const SizedBox(height: 12),
        GlassSegmentedControl(
          segments: const [
            GlassSegment(label: 'Day'),
            GlassSegment(label: 'Week'),
            GlassSegment(label: 'Month'),
          ],
          selectedIndex: segment,
          onSegmentSelected: onSegment,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassSlider'),
        const SizedBox(height: 16),
        GlassSlider(
          value: slider,
          onChanged: onSlider,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          label: 'Volume',
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            '${(slider * 100).round()}%',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.black,
            ),
          ),
        ),
        const SizedBox(height: 28),
        GlassSlider(
          value: slider,
          onChanged: onSlider,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          activeColor: CupertinoColors.activeBlue,
          divisions: 5,
          label: 'Discrete',
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassSwitch'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _label('Wi-Fi'),
            GlassSwitch(
              value: switchA,
              onChanged: onSwitchA,
              quality: GlassQuality.standard,
              settings: _settings,
              useOwnLayer: true,
              activeColor: CupertinoColors.activeGreen,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _label('Bluetooth'),
            GlassSwitch(
              value: switchB,
              onChanged: onSwitchB,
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

// =============================================================================
// Tab 2 — Lists
// =============================================================================

class _ListsTab extends StatelessWidget {
  const _ListsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
      children: [
        const _Heading('Lists', '分组列表 / 折叠面板 / 长按菜单'),
        const SizedBox(height: 32),

        GlassGroupedSection(
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          header: const _SectionLabel('GENERAL'),
          children: [
            GlassListTile(
              leading: const Icon(CupertinoIcons.wifi),
              title: _label('Wi-Fi'),
              subtitle: _sub('Home-5G'),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
              onTap: () {},
            ),
            GlassListTile(
              leading: const Icon(CupertinoIcons.bluetooth),
              title: _label('Bluetooth'),
              subtitle: _sub('2 devices connected'),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
              onTap: () {},
            ),
            GlassListTile(
              leading: const Icon(CupertinoIcons.bell),
              title: _label('Notifications'),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
              onTap: () {},
            ),
          ],
        ),

        const SizedBox(height: 24),

        GlassGroupedSection(
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
          header: const _SectionLabel('LONG-PRESS MENU'),
          children: [
            // GlassContextMenu wraps any child: long-press raises the iOS
            // context menu with a preview of the child itself.
            GlassContextMenu(
              quality: GlassQuality.standard,
              settings: _settings,
              actions: [
                GlassContextMenuAction(
                  icon: const Icon(CupertinoIcons.doc_on_doc),
                  child: const Text('Copy'),
                  onPressed: () {},
                ),
                GlassContextMenuAction(
                  icon: const Icon(CupertinoIcons.share),
                  child: const Text('Share'),
                  onPressed: () {},
                ),
                GlassContextMenuAction(
                  icon: const Icon(CupertinoIcons.trash),
                  child: const Text('Delete'),
                  isDestructive: true,
                  onPressed: () {},
                ),
              ],
              child: GlassListTile(
                leading: const Icon(CupertinoIcons.doc_text),
                title: _label('Long-press this row'),
                subtitle: _sub('Context menu'),
                onTap: () {},
              ),
            ),
            GlassListTile(
              leading: const Icon(CupertinoIcons.folder),
              title: _label('Documents'),
              subtitle: _sub('12 items'),
              onTap: () {},
            ),
          ],
        ),

        const SizedBox(height: 24),

        GlassDisclosureGroup.standalone(
          title: _label('Advanced', w: FontWeight.w600),
          subtitle: _sub('Tap to expand'),
          leading: const Icon(CupertinoIcons.gear_alt),
          quality: GlassQuality.standard,
          settings: _settings,
          children: [
            GlassListTile(
              leading: const Icon(CupertinoIcons.wrench),
              title: _label('Developer options'),
              onTap: () {},
            ),
            GlassListTile(
              leading: const Icon(CupertinoIcons.arrow_2_circlepath),
              title: _label('Reset settings'),
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}

// =============================================================================
// Tab 3 — Input
// =============================================================================

class _InputTab extends StatelessWidget {
  const _InputTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
      children: [
        const _Heading('Input', '搜索框 / 文本框 / 密码框 / 下拉选择'),
        const SizedBox(height: 32),

        const _SectionLabel('GlassSearchBar'),
        const SizedBox(height: 12),
        GlassSearchBar(
          placeholder: 'Search anything',
          onChanged: (_) {},
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassTextField'),
        const SizedBox(height: 12),
        GlassTextField(
          placeholder: 'Username',
          prefixIcon: const Icon(CupertinoIcons.person, size: 20),
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
        ),
        const SizedBox(height: 16),
        GlassTextField(
          placeholder: 'Notes (multi-line)',
          maxLines: 3,
          minLines: 3,
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassPasswordField'),
        const SizedBox(height: 12),
        GlassPasswordField(
          placeholder: 'Password',
          quality: GlassQuality.standard,
          settings: _settings,
          useOwnLayer: true,
        ),

        const SizedBox(height: 32),
        const _SectionLabel('GlassPullDownButton'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GlassPullDownButton(
              icon: const Icon(CupertinoIcons.ellipsis_circle),
              quality: GlassQuality.standard,
              settings: _settings,
              items: [
                GlassMenuItem(
                  title: 'Copy',
                  icon: const Icon(CupertinoIcons.doc_on_doc),
                  onTap: () {},
                ),
                GlassMenuItem(
                  title: 'Share',
                  icon: const Icon(CupertinoIcons.share),
                  onTap: () {},
                ),
                GlassMenuItem(
                  title: 'Delete',
                  icon: const Icon(CupertinoIcons.trash),
                  isDestructive: true,
                  onTap: () {},
                ),
              ],
            ),
            GlassPullDownButton(
              label: 'Sort By',
              icon: const Icon(CupertinoIcons.arrow_up_arrow_down),
              buttonWidth: 130,
              buttonShape: const LiquidRoundedRectangle(borderRadius: 22),
              quality: GlassQuality.standard,
              settings: _settings,
              items: [
                GlassMenuItem(title: 'Name', onTap: () {}),
                GlassMenuItem(title: 'Date', onTap: () {}),
                GlassMenuItem(title: 'Size', onTap: () {}),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// =============================================================================
// Tab 4 — Overlays
// =============================================================================

class _OverlaysTab extends StatelessWidget {
  const _OverlaysTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
      children: [
        const _Heading('Overlays', '弹层 / 抽屉 / 对话框 / 气泡'),
        const SizedBox(height: 32),

        _OverlayButton(
          label: 'GlassModalSheet',
          subtitle: 'Bottom drawer',
          icon: CupertinoIcons.rectangle_expand_vertical,
          onTap: () => GlassModalSheet.show<void>(
            context: context,
            quality: GlassQuality.standard,
            settings: _settings,
            builder: (context) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Modal Sheet',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: CupertinoColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '拖动顶部把手可以调整高度。',
                    style: TextStyle(
                      fontSize: 15,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: GlassButton.custom(
                      onTap: () => Navigator.of(context).pop(),
                      width: 140,
                      height: 46,
                      shape: const LiquidRoundedRectangle(borderRadius: 23),
                      quality: GlassQuality.standard,
                      useOwnLayer: true,
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        _OverlayButton(
          label: 'GlassActionSheet',
          subtitle: 'iOS action list',
          icon: CupertinoIcons.list_dash,
          onTap: () => showGlassActionSheet<void>(
            context: context,
            title: 'Choose Action',
            message: 'This cannot be undone',
            quality: GlassQuality.standard,
            settings: _settings,
            actions: [
              GlassActionSheetAction(
                label: 'Save to Photos',
                icon: const Icon(CupertinoIcons.photo),
                onPressed: () {},
              ),
              GlassActionSheetAction(
                label: 'Share',
                icon: const Icon(CupertinoIcons.share),
                onPressed: () {},
              ),
              GlassActionSheetAction(
                label: 'Delete',
                icon: const Icon(CupertinoIcons.trash),
                style: GlassActionSheetStyle.destructive,
                onPressed: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _OverlayButton(
          label: 'GlassConfirmationDialog',
          subtitle: 'Morphing dialog',
          icon: CupertinoIcons.exclamationmark_circle,
          onTap: () => showGlassConfirmationDialog<bool>(
            context: context,
            title: 'Delete item?',
            message: 'This action cannot be undone.',
            quality: GlassQuality.standard,
            settings: _settings,
            actions: [
              GlassConfirmationDialogAction(
                label: 'Cancel',
                onPressed: () => Navigator.of(context).pop(false),
              ),
              GlassConfirmationDialogAction(
                label: 'Delete',
                isDestructive: true,
                isPrimary: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        GlassPopover(
          popoverWidth: 240,
          quality: GlassQuality.standard,
          settings: _settings,
          triggerBuilder: (context, toggle) => _OverlayButton(
            label: 'GlassPopover',
            subtitle: 'Tap for a bubble',
            icon: CupertinoIcons.chat_bubble,
            onTap: toggle,
          ),
          contentBuilder: (context, close) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Popover',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.black,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '气泡内容可以放任意 widget。',
                  style: TextStyle(
                    fontSize: 14,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: GlassButton.custom(
                    onTap: close,
                    width: 80,
                    height: 36,
                    shape: const LiquidRoundedRectangle(borderRadius: 18),
                    quality: GlassQuality.standard,
                    useOwnLayer: true,
                    child: const Text(
                      'Done',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassButton.custom(
      onTap: onTap,
      width: double.infinity,
      height: 64,
      shape: const LiquidRoundedRectangle(borderRadius: 20),
      quality: GlassQuality.standard,
      settings: _settings,
      useOwnLayer: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(icon, size: 22, color: CupertinoColors.black),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: CupertinoColors.systemGrey,
            ),
          ],
        ),
      ),
    );
  }
}
