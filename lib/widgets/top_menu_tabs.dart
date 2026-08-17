import 'package:flutter/material.dart';

class TabItem {
  final String label;
  final String mark;

  TabItem({required this.label, required this.mark});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TabItem &&
          runtimeType == other.runtimeType &&
          mark == other.mark;

  @override
  int get hashCode => mark.hashCode;

  @override
  String toString() {
    return 'TabItem(title: $label, mark: $mark)';
  }
}

class Tabs extends StatefulWidget {
  final List<TabItem> tabs;
  final ValueChanged<TabItem> onTabSelected;
  final int initialIndex;
  final Color labelColor;
  final Color underlineTabColor;
  final Color unselectedColor;
  final Color bgColor;

  const Tabs({
    super.key,
    required this.tabs,
    required this.onTabSelected,
    this.initialIndex = 0,
    required this.labelColor,
    required this.underlineTabColor,
    required this.unselectedColor,
    this.bgColor = Colors.transparent,
  });
  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> with SingleTickerProviderStateMixin {
  late TabController _controller;
  late int _selectedIndex;

  @override
  void initState() {
    _selectedIndex = widget.initialIndex.clamp(0, widget.tabs.length - 1);
    _controller = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: _selectedIndex,
    );
    _controller.addListener(_onTabChanged);
    super.initState();
  }

  void _onTabChanged() {
    if (_controller.indexIsChanging) return;
    final idx = _controller.index;
    if (idx != _selectedIndex) {
      _selectedIndex = idx;
      widget.onTabSelected(widget.tabs[idx]);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTabChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: widget.bgColor,
      height: 44,
      child: TabBar(
        controller: _controller,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        labelPadding: const EdgeInsets.symmetric(horizontal: 12.0),
        labelStyle: theme.textTheme.bodyMedium!.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: theme.textTheme.bodyMedium!.copyWith(
          fontWeight: FontWeight.w600,
        ),
        labelColor: widget.labelColor,
        unselectedLabelColor: widget.unselectedColor,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 3.0, color: widget.underlineTabColor),
          insets: const EdgeInsets.symmetric(horizontal: 0),
        ),
        indicatorSize: TabBarIndicatorSize.label,
        onTap: (index) {
          if (index != _selectedIndex) {
            _selectedIndex = index;
            widget.onTabSelected(widget.tabs[index]);
            setState(() {});
          }
        },
        tabs: widget.tabs
            .map((tab) => Tab(child: Text(tab.label)))
            .toList(growable: false),
      ),
    );
  }
}
