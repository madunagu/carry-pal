import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable rounded bottom sheet widget for forms over maps
class RoundedBottomSheet extends StatefulWidget {
  final Widget child;
  final double? height;
  final Color? backgroundColor;
  final bool draggable;
  final double? minHeight;
  final double? maxHeight;
  final double initialHeightFraction;
  final Function(double heightFraction)? onHeightChanged;
  final ScrollController? scrollController;
  final Function(bool isExpanded)? onExpansionChanged;

  const RoundedBottomSheet({
    super.key,
    required this.child,
    this.height,
    this.backgroundColor,
    this.draggable = false,
    this.minHeight,
    this.maxHeight,
    this.initialHeightFraction = 0.6,
    this.onHeightChanged,
    this.scrollController,
    this.onExpansionChanged,
  });

  @override
  State<RoundedBottomSheet> createState() => _RoundedBottomSheetState();
}

class _RoundedBottomSheetState extends State<RoundedBottomSheet> {
  double _currentHeight = 0.6; // Initial height as fraction of screen
  bool _isDragging = false;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _currentHeight = widget.height != null
        ? widget.height! / MediaQuery.of(context).size.height
        : widget.initialHeightFraction;
    _isExpanded = _currentHeight >= 0.9; // Consider expanded when >90%


    // Listen to scroll controller for expansion logic
    if (widget.scrollController != null) {
      widget.scrollController!.addListener(_handleScrollController);
    }
  }

  @override
  void dispose() {
    if (widget.scrollController != null) {
      widget.scrollController!.removeListener(_handleScrollController);
    }
    super.dispose();
  }

  void _handleScrollController() {
    // This is a fallback method for scroll controller listener
    // The main logic is handled in the NotificationListener
  }

  void _handleScroll(ScrollNotification notification) {
    if (widget.scrollController == null) return;

    final scrollPosition = widget.scrollController!.position;
    final currentScroll = scrollPosition.pixels;
    final maxScroll = scrollPosition.maxScrollExtent;

    if (notification is ScrollUpdateNotification) {
      final scrollDelta = notification.scrollDelta ?? 0;

      // Handle upward scrolling (expanding/collapsing)
      if (scrollDelta < 0) { // Scrolling up
        if (!_isExpanded && currentScroll <= 0) {
          // At top of content and sheet is collapsed - expand sheet first
          setState(() {
            final screenHeight = MediaQuery.of(context).size.height;
            _currentHeight = (widget.maxHeight ?? screenHeight * 0.95) / screenHeight;
            _isExpanded = true;
            widget.onExpansionChanged?.call(true);
            widget.onHeightChanged?.call(_currentHeight);
          });
        } else if (_isExpanded && currentScroll >= maxScroll - 2) {
          // At bottom of content and sheet is expanded - collapse sheet
          setState(() {
            final screenHeight = MediaQuery.of(context).size.height;
            _currentHeight = (widget.minHeight ?? screenHeight * 0.4) / screenHeight;
            _isExpanded = false;
            widget.onExpansionChanged?.call(false);
            widget.onHeightChanged?.call(_currentHeight);
          });
        }
        // If sheet is expanded and not at bottom, let content scroll normally
      }

      // Handle downward scrolling (collapsing)
      else if (scrollDelta > 0) { // Scrolling down
        if (_isExpanded && currentScroll <= 5) {
          // At top of content and sheet is expanded - collapse sheet
          setState(() {
            final screenHeight = MediaQuery.of(context).size.height;
            _currentHeight = (widget.minHeight ?? screenHeight * 0.4) / screenHeight;
            _isExpanded = false;
            widget.onExpansionChanged?.call(false);
            widget.onHeightChanged?.call(_currentHeight);
          });
        }
        // If sheet is already collapsed, let content scroll normally (though there might be none)
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      bottom: 0,
      left: 0,
      right: 0,
      top: screenHeight - (screenHeight * _currentHeight),
      child: GestureDetector(
        onVerticalDragUpdate: widget.draggable ? _handleDragUpdate : null,
        onVerticalDragEnd: widget.draggable ? _handleDragEnd : null,
        child: Container(
          height: screenHeight * _currentHeight,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? AppTheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), // More rounded
              topRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle with animation
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(top: 16, bottom: 12),
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: _isDragging
                      ? AppTheme.primary.withOpacity(0.5)
                      : AppTheme.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification) {
                      _handleScroll(notification);
                    }
                    return false;
                  },
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _isDragging = true;
      final screenHeight = MediaQuery.of(context).size.height;
      final minHeightFraction = (widget.minHeight ?? screenHeight * 0.4) / screenHeight;
      final maxHeightFraction = (widget.maxHeight ?? screenHeight * 0.95) / screenHeight;
      final newHeight = _currentHeight - (details.delta.dy / screenHeight);
      _currentHeight = newHeight.clamp(minHeightFraction, maxHeightFraction);

      final wasExpanded = _isExpanded;
      _isExpanded = _currentHeight >= 0.9;

      if (wasExpanded != _isExpanded) {
        widget.onExpansionChanged?.call(_isExpanded);
      }

      widget.onHeightChanged?.call(_currentHeight);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
    });

    final screenHeight = MediaQuery.of(context).size.height;
    final minHeightFraction = (widget.minHeight ?? screenHeight * 0.4) / screenHeight;
    final maxHeightFraction = (widget.maxHeight ?? screenHeight * 0.95) / screenHeight;

    final velocity = details.velocity.pixelsPerSecond.dy;

    if (velocity.abs() > 500) {
      // Fast swipe
      if (velocity > 0) {
        // Swipe down - minimize
        _currentHeight = minHeightFraction;
      } else {
        // Swipe up - maximize
        _currentHeight = maxHeightFraction;
      }
    } else {
      // Snap based on current position
      if (_currentHeight > (maxHeightFraction + minHeightFraction) / 2) {
        _currentHeight = maxHeightFraction;
      } else {
        _currentHeight = minHeightFraction;
      }
    }

    final wasExpanded = _isExpanded;
    _isExpanded = _currentHeight >= 0.9;

    if (wasExpanded != _isExpanded) {
      widget.onExpansionChanged?.call(_isExpanded);
    }

    setState(() {});
    widget.onHeightChanged?.call(_currentHeight);
  }
}