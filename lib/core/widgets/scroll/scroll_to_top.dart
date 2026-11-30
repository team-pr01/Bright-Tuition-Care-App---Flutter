import 'package:btcclient/core/config/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ScrollToTop extends StatefulWidget {
  final ScrollController controller;
  final Widget child;

  final double scrollThreshold;
  final double right;
  final double bottom;
  final Duration animationDuration;

  const ScrollToTop({
    super.key,
    required this.controller,
    required this.child,
    this.scrollThreshold = 300,
    this.right = 20,
    this.bottom = 20,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<ScrollToTop> createState() => _ScrollToTopState();
}

class _ScrollToTopState extends State<ScrollToTop> {
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    _onScroll();
  }

  @override
  void didUpdateWidget(covariant ScrollToTop oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
      _onScroll();
    }
  }

  void _onScroll() {
    if (!widget.controller.hasClients) return;

    final shouldShow =
        widget.controller.position.pixels > widget.scrollThreshold;

    if (_showButton != shouldShow && mounted) {
      setState(() {
        _showButton = shouldShow;
      });
    }
  }

  void _scrollToTop() {
    if (!widget.controller.hasClients) return;

    widget.controller.animateTo(
      0,
      duration: widget.animationDuration,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          right: widget.right,
          bottom: widget.bottom,
          child: IgnorePointer(
            ignoring: !_showButton,
            child: AnimatedOpacity(
              opacity: _showButton ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: FloatingActionButton(
                mini: true,
                heroTag: null,
                shape: const CircleBorder(),
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary01,
                elevation: 4,
                onPressed: _showButton ? _scrollToTop : null,
                child: Transform.rotate(
                  angle: -3.141592653589793 / 2,
                  child: SvgPicture.asset(
                    'assets/icons/operations/arrow_right_double.svg',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primary01,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
