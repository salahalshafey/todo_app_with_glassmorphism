import 'package:flutter/material.dart';

/// Responsive breakpoints
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}

/// Layout type based on screen size
enum LayoutType { mobile, tablet, desktop }

/// Get layout type for current screen width
LayoutType getLayoutType(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width < Breakpoints.mobile) return LayoutType.mobile;
  if (width < Breakpoints.tablet) return LayoutType.tablet;
  return LayoutType.desktop;
}

/// Responsive scaffold that adapts to screen size
class ResponsiveScaffold extends StatelessWidget {
  final Widget? sidebar;
  final Widget body;
  final Widget? detailPane;
  final Widget? floatingActionButton;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    this.sidebar,
    required this.body,
    this.detailPane,
    this.floatingActionButton,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final layoutType = getLayoutType(context);

    return Scaffold(
      backgroundColor: backgroundColor ?? Colors.transparent,
      appBar: appBar,
      body: _buildBody(context, layoutType),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: layoutType == LayoutType.mobile
          ? bottomNavigationBar
          : null,
    );
  }

  Widget _buildBody(BuildContext context, LayoutType layoutType) {
    switch (layoutType) {
      case LayoutType.mobile:
        return body;

      case LayoutType.tablet:
        if (detailPane != null) {
          return Row(
            children: [
              Expanded(flex: 1, child: body),
              const VerticalDivider(width: 1),
              Expanded(flex: 1, child: detailPane!),
            ],
          );
        }
        return body;

      case LayoutType.desktop:
        return Row(
          children: [
            if (sidebar != null) ...[
              SizedBox(width: 280, child: sidebar!),
              const VerticalDivider(width: 1),
            ],
            Expanded(flex: detailPane != null ? 2 : 3, child: body),
            if (detailPane != null) ...[
              const VerticalDivider(width: 1),
              Expanded(flex: 2, child: detailPane!),
            ],
          ],
        );
    }
  }
}

/// Helper widget for responsive visibility
class ResponsiveVisibility extends StatelessWidget {
  final Widget child;
  final bool visibleOnMobile;
  final bool visibleOnTablet;
  final bool visibleOnDesktop;

  const ResponsiveVisibility({
    super.key,
    required this.child,
    this.visibleOnMobile = true,
    this.visibleOnTablet = true,
    this.visibleOnDesktop = true,
  });

  @override
  Widget build(BuildContext context) {
    final layoutType = getLayoutType(context);

    bool isVisible;
    switch (layoutType) {
      case LayoutType.mobile:
        isVisible = visibleOnMobile;
        break;
      case LayoutType.tablet:
        isVisible = visibleOnTablet;
        break;
      case LayoutType.desktop:
        isVisible = visibleOnDesktop;
        break;
    }

    return isVisible ? child : const SizedBox.shrink();
  }
}

/// Responsive padding wrapper
class ResponsivePadding extends StatelessWidget {
  final Widget child;
  final EdgeInsets mobilePadding;
  final EdgeInsets tabletPadding;
  final EdgeInsets desktopPadding;

  const ResponsivePadding({
    super.key,
    required this.child,
    this.mobilePadding = const EdgeInsets.all(16),
    this.tabletPadding = const EdgeInsets.all(24),
    this.desktopPadding = const EdgeInsets.all(32),
  });

  @override
  Widget build(BuildContext context) {
    final layoutType = getLayoutType(context);

    EdgeInsets padding;
    switch (layoutType) {
      case LayoutType.mobile:
        padding = mobilePadding;
        break;
      case LayoutType.tablet:
        padding = tabletPadding;
        break;
      case LayoutType.desktop:
        padding = desktopPadding;
        break;
    }

    return Padding(padding: padding, child: child);
  }
}

/// Responsive grid delegate
SliverGridDelegate responsiveGridDelegate(
  BuildContext context, {
  double mobileColumns = 1,
  double tabletColumns = 2,
  double desktopColumns = 3,
  double mainAxisSpacing = 16,
  double crossAxisSpacing = 16,
  double childAspectRatio = 1,
}) {
  final layoutType = getLayoutType(context);

  int columns;
  switch (layoutType) {
    case LayoutType.mobile:
      columns = mobileColumns.toInt();
      break;
    case LayoutType.tablet:
      columns = tabletColumns.toInt();
      break;
    case LayoutType.desktop:
      columns = desktopColumns.toInt();
      break;
  }

  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    mainAxisSpacing: mainAxisSpacing,
    crossAxisSpacing: crossAxisSpacing,
    childAspectRatio: childAspectRatio,
  );
}
