import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';

/// 为纵向列表和整屏卡片提供下拉刷新与本地分页。
class RefreshableFeed extends StatefulWidget {
  const RefreshableFeed({
    required this.itemCount,
    required this.onRefresh,
    required this.empty,
    required this.builder,
    this.refreshEdgeOffset = 0,
    super.key,
  });

  final int itemCount;
  final Future<bool> Function() onRefresh;
  final Widget empty;
  final Widget Function(BuildContext, int visibleCount) builder;
  final double refreshEdgeOffset;

  @override
  State<RefreshableFeed> createState() => _RefreshableFeedState();
}

/// 保存当前列表已展开的条数及单次上拉手势的状态。
class _RefreshableFeedState extends State<RefreshableFeed> {
  static const _pageSize = 6;
  static const _loadDragThreshold = 40.0;

  int _limit = _pageSize;
  double _tailDrag = 0;
  bool _handledDrag = false;
  bool _isRefreshing = false;

  /// 成功读取最新数据后回到首批结果。
  Future<void> _refresh() async {
    _isRefreshing = true;
    try {
      if (await widget.onRefresh() && mounted) {
        setState(() => _limit = _pageSize);
      }
    } finally {
      _isRefreshing = false;
    }
  }

  /// 仅在用户主动上拉越过列表末尾时追加一批，兼容回弹与夹紧滚动。
  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 ||
        metrics.axisDirection != AxisDirection.down) {
      return false;
    }
    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _tailDrag = 0;
      _handledDrag = false;
    }
    if (metrics.extentAfter > 0) _tailDrag = 0;
    if (_handledDrag ||
        _isRefreshing ||
        widget.itemCount == 0 ||
        metrics.extentAfter > 0) {
      return false;
    }

    final DragUpdateDetails? drag = switch (notification) {
      ScrollUpdateNotification(:final dragDetails)
          when metrics.pixels > metrics.maxScrollExtent =>
        dragDetails,
      OverscrollNotification(:final dragDetails) => dragDetails,
      _ => null,
    };
    final delta = drag?.primaryDelta ?? 0;
    if (delta >= 0) {
      if (delta > 0) _tailDrag = 0;
      return false;
    }

    _tailDrag -= delta;
    if (_tailDrag >= _loadDragThreshold) {
      _handledDrag = true;
      if (_limit < widget.itemCount) {
        setState(() => _limit += _pageSize);
      } else {
        AppToast.show('没有更多了');
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final visibleCount = widget.itemCount.clamp(0, _limit);
    return RefreshIndicator(
      edgeOffset: widget.refreshEdgeOffset,
      onRefresh: _refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        // 空态也保留可下拉的滚动容器。
        child: visibleCount == 0
            ? CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: widget.empty,
                  ),
                ],
              )
            : widget.builder(context, visibleCount),
      ),
    );
  }
}
