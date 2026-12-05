import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Widget reutilizable para listas con refresh indicator e infinite scroll
class RefreshableList<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback? onLoadMore;
  final EdgeInsets? padding;

  const RefreshableList({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    this.onLoadMore,
    this.padding,
  });

  @override
  State<RefreshableList<T>> createState() => _RefreshableListState<T>();
}

class _RefreshableListState<T> extends State<RefreshableList<T>> {
  bool _hasTriggeredLoad = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 &&
        widget.onLoadMore != null &&
        notification.metrics.extentAfter <= 200 &&
        !_hasTriggeredLoad) {
      _hasTriggeredLoad = true;
      widget.onLoadMore!();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _hasTriggeredLoad = false;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      color: AppColors.primaryGold,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.builder(
          padding: widget.padding ?? const EdgeInsets.all(16),
          itemCount: widget.items.length,
          itemBuilder: (context, index) {
            return widget.itemBuilder(context, widget.items[index], index);
          },
        ),
      ),
    );
  }
}
