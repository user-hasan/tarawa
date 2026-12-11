import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_opacity.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/components/navigation_theme.dart';
import '../../routes/app_routes.dart';
import '../../routes/demo_session.dart';
import 'app_logo.dart';

/// Responsive TAR-02 application shell.
///
/// One shell, three layouts driven by width breakpoints:
///
/// * `< 600px` — floating pill bottom bar with the five primary destinations
///   plus a [Drawer] holding every destination;
/// * `600–1023px` — [NavigationRail] (extended from 840px so Arabic labels
///   stay fully readable);
/// * `>= 1024px` — fixed [AppSizes.sidebarWidth] sidebar with the official
///   logo, every destination and the demo user at the bottom.
///
/// A unified top bar shows the active page title, an alerts shortcut and the
/// demo user menu (login state is owned by [DemoSession]). Content pages are
/// supplied by the router; this widget only frames them.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.session,
    required this.currentPath,
    required this.child,
    this.bottomSelectedIndex = 0,
  });

  /// Demo session used for the user menu and logout.
  final DemoSession session;

  /// The resolved route currently displayed (detail ids included).
  final String currentPath;

  /// Page body supplied by the router.
  final Widget child;

  /// Last selected bottom-bar index, supplied by the router. Kept valid even
  /// on drawer-only sections because `NavigationBar` has no "none" state.
  final int bottomSelectedIndex;

  /// Width below which the phone layout (bottom bar + drawer) is used.
  static const double phoneBreakpoint = 600;

  /// Width from which the desktop sidebar layout is used.
  static const double desktopBreakpoint = 1024;

  /// Width from which the rail is extended with visible labels.
  static const double extendedRailBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final ParsedAppRoute parsed = parseAppRoute(currentPath);
    final AppDestination? active = parsed.destination;
    final PreferredSizeWidget topBar = _ShellTopBar(
      title: active?.label ?? 'طراوة',
      session: session,
      showUserName: width >= phoneBreakpoint,
      onAlerts: () => _go(context, AppRouteNames.alerts),
      onLogout: () => _logout(context),
    );

    if (width < phoneBreakpoint) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: topBar,
        // A lighter barrier than the standard scrim: the drawer's backdrop
        // blur samples the page through it, and the full scrim would grey
        // out the frosted glass.
        drawerScrimColor: AppColors.textPrimary.withValues(
          alpha: AppOpacity.drawerScrim,
        ),
        drawer: _ShellDrawer(
          activePath: parsed.sectionPath,
          onNavigate: (String path) => _goFromDrawer(context, path),
          onLogout: () => _logout(context),
        ),
        bottomNavigationBar: _BottomBar(
          selectedIndex: bottomSelectedIndex,
          onNavigate: (String path) => _go(context, path),
        ),
        body: child,
      );
    }

    if (width < desktopBreakpoint) {
      final bool extended = width >= extendedRailBreakpoint;
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: topBar,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // NavigationRail lays its destinations out in a Column with an
            // Expanded spacer, so it needs a bounded height and cannot live
            // in an unbounded scroll view. On short viewports (e.g. 600px
            // tall) 11 destinations overflow, so only then do we give the
            // rail an explicit taller height inside a scroll view.
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double requiredHeight =
                      (extended ? 96 : 64) +
                      appDestinations.length * (extended ? 76 : 60);
                  final Widget rail = NavigationRail(
                    extended: extended,
                    leading: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: extended
                          ? const _SidebarBrand(compact: false)
                          : const TarawaLogo(height: 40),
                    ),
                    selectedIndex: _indexOfSection(parsed.sectionPath),
                    onDestinationSelected: (int index) =>
                        _go(context, appDestinations[index].path),
                    labelType: extended
                        ? NavigationRailLabelType.all
                        : NavigationRailLabelType.none,
                    destinations: <NavigationRailDestination>[
                      for (final AppDestination destination in appDestinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: Text(destination.label),
                        ),
                    ],
                  );
                  if (constraints.maxHeight >= requiredHeight) {
                    return rail;
                  }
                  return SingleChildScrollView(
                    child: SizedBox(height: requiredHeight, child: rail),
                  );
                },
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: topBar,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Sidebar(
            activePath: parsed.sectionPath,
            onNavigate: (String path) => _go(context, path),
            onLogout: () => _logout(context),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  int _indexOfSection(String sectionPath) {
    final int index = appDestinations.indexWhere(
      (AppDestination destination) => destination.path == sectionPath,
    );
    return index < 0 ? 0 : index;
  }

  void _go(BuildContext context, String path) {
    if (path == currentPath) {
      return;
    }
    Navigator.of(context).pushNamed(path);
  }

  void _goFromDrawer(BuildContext context, String path) {
    final NavigatorState navigator = Navigator.of(context);
    navigator.pop(); // Close the drawer first.
    if (path != currentPath) {
      navigator.pushNamed(path);
    }
  }

  void _logout(BuildContext context) {
    session.logout();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouteNames.login, (Route<dynamic> _) => false);
  }
}

/// Unified top bar: page title, alerts shortcut and demo user menu.
class _ShellTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _ShellTopBar({
    required this.title,
    required this.session,
    required this.showUserName,
    required this.onAlerts,
    required this.onLogout,
  });

  final String title;
  final DemoSession session;
  final bool showUserName;
  final VoidCallback onAlerts;
  final VoidCallback onLogout;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: <Widget>[
        IconButton(
          tooltip: 'التنبيهات',
          onPressed: onAlerts,
          icon: const Icon(Icons.notifications_outlined),
        ),
        PopupMenuButton<String>(
          tooltip: DemoSession.demoUserName,
          onSelected: (String value) {
            if (value == 'logout') {
              onLogout();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'profile',
              enabled: false,
              child: Text('الملف التجريبي — قريبًا'),
            ),
            const PopupMenuItem<String>(
              value: 'logout',
              child: Text('تسجيل الخروج'),
            ),
          ],
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              end: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Text(
                    'ط',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                if (showUserName) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    DemoSession.demoUserName,
                    style: AppTextStyles.labelLarge,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone bottom bar with the five primary destinations.
/// Floating pill bottom bar for the phone layout.
///
/// A white, fully rounded bar floats above the canvas with the shared
/// [AppShadows.md] elevation. Each destination is a circular button: the
/// active one is filled with the brand [AppGradients.hero] gradient and a
/// white icon, inactive ones sit on a quiet surface tint. Labels live in
/// semantics/tooltips (the reference design is icon-only), and the whole
/// item stays a 48px touch target from [AppSizes.touchTarget].
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selectedIndex, required this.onNavigate});

  /// Always within `0..4` (see [AppShell.bottomSelectedIndex]).
  final int selectedIndex;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final List<AppDestination> destinations = bottomBarDestinations;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.md,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              child: Row(
                children: <Widget>[
                  for (int index = 0; index < destinations.length; index++)
                    Expanded(
                      child: _BottomBarItem(
                        destination: destinations[index],
                        selected: index == selectedIndex,
                        onTap: () => onNavigate(destinations[index].path),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One circular destination inside the floating [_BottomBar].
class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: destination.label,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            // Bounded height is essential: an unbounded Center inside the
            // bottom-bar slot expands to the full screen height and its
            // InkWell would swallow taps meant for the page above.
            child: SizedBox(
              height: AppSizes.touchTarget,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: selected ? AppGradients.hero : null,
                    color: selected ? null : AppColors.surfaceAlt,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.touchTarget,
                    child: Icon(
                      selected ? destination.selectedIcon : destination.icon,
                      size: AppSizes.iconLg,
                      color: selected
                          ? AppColors.onPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Official brand block: logo mark plus the app name and system subtitle.
class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand({this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const TarawaLogo(height: 64);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const TarawaLogo(height: 56),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('طراوة', style: AppTextStyles.titleLarge),
            Text('نظام مراقبة جودة مياه الري', style: AppTextStyles.caption),
          ],
        ),
      ],
    );
  }
}

/// Desktop fixed sidebar (>= 1024px).
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.activePath,
    required this.onNavigate,
    required this.onLogout,
  });

  final String activePath;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    // Material owns the surface color so destination ListTiles can paint
    // their selection/ink on it; the DecoratedBox below draws only the edge.
    return Material(
      color: AppColors.surface,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: BorderDirectional(end: BorderSide(color: AppColors.border)),
        ),
        child: SizedBox(
          width: AppSizes.sidebarWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: const _SidebarBrand(),
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.md,
                  ),
                  children: <Widget>[
                    for (final AppDestination destination in appDestinations)
                      _SidebarTile(
                        destination: destination,
                        selected: destination.path == activePath,
                        onTap: () => onNavigate(destination.path),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _DemoUserCard(onLogout: onLogout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One sidebar/drawer destination row with a clear active state.
class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: ListTile(
        selected: selected,
        selectedTileColor: AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        leading: Icon(selected ? destination.selectedIcon : destination.icon),
        title: Text(destination.label),
        onTap: onTap,
      ),
    );
  }
}

/// Demo user summary pinned to the bottom of sidebar and drawer.
class _DemoUserCard extends StatelessWidget {
  const _DemoUserCard({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: AppColors.mint,
              child: Text(
                'ط',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    DemoSession.demoUserName,
                    style: AppTextStyles.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    DemoSession.demoUserRole,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: onLogout,
              icon: const Icon(Icons.logout, color: AppColors.primaryDark),
            ),
          ],
        ),
      ),
    );
  }
}

/// Phone drawer in the premium frosted-glass style.
///
/// The panel is real glass, not a translucent white: a [BackdropFilter] with
/// the strong blur token diffuses the page behind the drawer, layered with
/// the stronger glass tint and sheen tokens so the panel stays bright and
/// labels remain legible, and clipped to one gentle arc along its inner
/// edge. The arc is deliberately shallow (see [_drawerArcEdge]): the panel
/// keeps a balanced width from top to bottom instead of spending a large
/// share of the drawer width on the sweep, leaving comfortable room for
/// rows at every height. There is no straight strip behind the arc and no
/// separate decorative element — the single curved edge is the whole shape.
///
/// Destinations are straight rows (circular mint icon badges plus dark Arabic
/// labels) in a scrollable list, with the selected row as a mint pill that
/// wraps its content and therefore never crosses the arc. The official logo
/// sits larger in a soft glow at the top corner, exploiting the wider panel
/// the retuned arc provides up there, and the demo user card floats over the
/// arc's lower end, crossing the glass edge like the reference.
///
/// The arc mirrors automatically: in RTL the drawer sits on the right and the
/// curve bows toward the content; in LTR everything flips. Hit areas and
/// semantics stay rectangular in logical terms (transforms are purely
/// visual), so taps, focus and screen readers behave normally. The drawer's
/// own slide animation carries the arc, blur and tint together.
class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer({
    required this.activePath,
    required this.onNavigate,
    required this.onLogout,
  });

  final String activePath;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  /// Drawer width for the curved glass panel. This is the widest the phone
  /// layout allows (screen width minus the 56px barrier allowance at 360px),
  /// giving the large arc and labels comfortable room.
  static const double _drawerWidth = 304;

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = Directionality.of(context);

    return Theme(
      data: Theme.of(context).copyWith(
        drawerTheme: AppNavigation.drawer.copyWith(
          width: _drawerWidth,
          backgroundColor: AppColors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
        ),
      ),
      child: Drawer(
        child: Stack(
          children: <Widget>[
            ClipPath(
              clipper: _DrawerArcClipper(direction),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: BackdropFilter(
                      // Strong blur is reserved for exceptional surfaces;
                      // this full-height panel is one of them. Together with
                      // the stronger tint it reads as bright frosted glass
                      // instead of the grey wash the softer tokens produced.
                      filter: ImageFilter.blur(
                        sigmaX: AppSizes.blurStrong,
                        sigmaY: AppSizes.blurStrong,
                      ),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.glassTintStrong,
                        ),
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppGradients.glassSheen,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _ArcBorderPainter(direction)),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          // The SafeArea above already keeps this clear of
                          // the status bar/notch, so the top padding can be
                          // tighter and the logo can sit higher in the wider
                          // panel the retuned arc leaves at the top.
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                            AppSpacing.xs,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Stack(
                              alignment: Alignment.center,
                              children: <Widget>[
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryLight,
                                  ),
                                  child: SizedBox.square(
                                    dimension:
                                        AppSpacing.huge * 2 + AppSpacing.xs,
                                  ),
                                ),
                                // The bundled asset itself is untouched; only
                                // its rendered size grows (72 -> 88).
                                const TarawaLogo(height: 88),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.huge,
                              // Room for the floating user card pinned below.
                              AppSpacing.huge * 2,
                            ),
                            children: <Widget>[
                              for (final AppDestination destination
                                  in appDestinations)
                                _CurvedDestinationTile(
                                  destination: destination,
                                  selected: destination.path == activePath,
                                  onTap: () => onNavigate(destination.path),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The user card floats above the clipped glass panel, crossing
            // the arc at the bottom exactly like the reference design.
            PositionedDirectional(
              start: AppSpacing.md,
              end: AppSpacing.md,
              bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.md,
              child: _DemoUserCard(onLogout: onLogout),
            ),
          ],
        ),
      ),
    );
  }
}

/// The gentle inner arc of the glass drawer, as a path along the panel edge.
///
/// One cubic Bézier from the top edge (32% across) bowing toward the content
/// to roughly 20% across through the upper middle and returning to 26%
/// across at the bottom. At the 304px drawer width the panel is therefore
/// about 207px wide at the top, 244px through the middle and 225px at the
/// bottom — a balanced sweep of ~37px instead of the previous 176->262px
/// (86px) leaf, so the curve no longer spends a large share of the drawer
/// width at the top and destination rows keep a consistent usable width.
/// The rows, logo and selected pill are all sized to fit inside the narrowest
/// panel width they meet. In RTL the panel sits on the right, so fractions
/// measure from the left edge; LTR mirrors them.
Path _drawerArcEdge(Size size, TextDirection direction) {
  final bool rtl = direction == TextDirection.rtl;
  double x(double fraction) =>
      rtl ? fraction * size.width : (1 - fraction) * size.width;
  return Path()
    ..moveTo(x(0.32), 0)
    ..cubicTo(
      x(0.15),
      size.height * 0.24,
      x(0.18),
      size.height * 0.55,
      x(0.26),
      size.height,
    );
}

/// Clips the drawer panel to [_drawerArcEdge] plus its outer edge.
class _DrawerArcClipper extends CustomClipper<Path> {
  const _DrawerArcClipper(this.direction);

  final TextDirection direction;

  @override
  Path getClip(Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return Path();
    }
    final double outerX = direction == TextDirection.rtl ? size.width : 0;
    return Path()
      ..addPath(_drawerArcEdge(size, direction), Offset.zero)
      ..lineTo(outerX, size.height)
      ..lineTo(outerX, 0)
      ..close();
  }

  @override
  bool shouldReclip(_DrawerArcClipper oldClipper) {
    return direction != oldClipper.direction;
  }
}

/// One destination row inside the glass drawer, straight (no tilt) as in the
/// reference: a circular mint icon badge at the drawer's start edge followed
/// by the dark Arabic label. Every row uses the same badge/icon sizes and the
/// same 16px label style (heavier when selected), with a consistent gap
/// below the row. The selected row wraps icon and label in one pill on a
/// clearly visible light-green tint. The icon badge sits flush in the pill's
/// start corner (the right corner in RTL) with only the `xxs` token between
/// badge and pill border, and the [Align] shrink-wraps the pill to its
/// content: its far corner ends shortly after the label, inside the
/// arc-shaped glass panel, instead of stretching across the list to the
/// curve. Every destination uses this same tile, so the corner treatment
/// applies to whichever row is active; inactive rows keep the identical
/// start padding, so all badges stay on one vertical line.
class _CurvedDestinationTile extends StatelessWidget {
  const _CurvedDestinationTile({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Consistent breathing room between rows; the list itself scrolls when
      // the viewport is too short for all eleven destinations plus the logo
      // and the pinned user card.
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.label,
        onTap: onTap,
        child: ExcludeSemantics(
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            onTap: onTap,
            // The Align loosens the list's tight cross-axis constraint so
            // the pill shrink-wraps its content at the start edge instead
            // of filling the row width out to the arc, while the InkWell
            // above it keeps the full row as the tap target.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // Mint (not the paler primaryLight) so the active row stays
                  // clearly distinct on the bright frosted glass.
                  color: selected ? AppColors.mint : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  // Start padding is only `xxs`: the badge sits in the
                  // pill's corner with no visible margin to the pill edge.
                  // The end padding stays `md`, giving the label a small
                  // run-out before the pill's far rounded corner.
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.xxs,
                    AppSpacing.xxs,
                    AppSpacing.md,
                    AppSpacing.xxs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.mint,
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryDark
                                : AppColors.border,
                            width: 1.5,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: AppSizes.touchTarget - AppSpacing.xs,
                          child: Icon(
                            selected
                                ? destination.selectedIcon
                                : destination.icon,
                            size: AppSizes.iconXl,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          destination.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // 16px (titleMedium) instead of 14px: larger and
                          // heavier in the selected state, same size for every
                          // row so the badges keep one vertical line.
                          style: AppTextStyles.titleMedium.copyWith(
                            color: selected
                                ? AppColors.primaryDark
                                : AppColors.textPrimary,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the curved inner edge of the glass drawer: a bright glass rim
/// with a hairline border traced over it, following [_drawerArcEdge].
class _ArcBorderPainter extends CustomPainter {
  const _ArcBorderPainter(this.direction);

  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }
    final Path path = _drawerArcEdge(size, direction);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.glassBorder,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.border,
    );
  }

  @override
  bool shouldRepaint(_ArcBorderPainter oldDelegate) {
    return direction != oldDelegate.direction;
  }
}
