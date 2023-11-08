import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'unit.dart';

class TooptipButton extends StatefulWidget {
  final Widget tooltipContent;
  String nodeName;
  TooptipButton(
      {super.key, required this.nodeName, required this.tooltipContent});

  @override
  _TooptipButtonState createState() => _TooptipButtonState();
}

class _TooptipButtonState extends State<TooptipButton> {
  bool _showTooltip = false;
  late OverlayEntry _overlayEntry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // hideToopTip();
    // MyInheritedWidget.of(context)?.addListener(hideToopTip);
  }

  @override
  void dispose() {
    // MyInheritedWidget.of(context)?.removeListener(hideToopTip);
    super.dispose();
    try {
      _overlayEntry.remove();
    } catch (e) {
      
    }
  }

  void _handleEvent() {
    setState(() {});
  }

  hideToopTip() {
    if (_showTooltip) {
      _overlayEntry.remove();
    }
    _showTooltip = false;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<nodeValueController>(builder: (_) {
      if (_.hidenTooptip.value) {
        hideToopTip();
      }
      return GestureDetector(
          onTap: () {
            _.hidenTooptip.value = false;
            _showTooltip = !_showTooltip;
            if (_showTooltip) {
              final RenderBox button = context.findRenderObject() as RenderBox;
              final RenderBox overlay =
                  Overlay.of(context)!.context.findRenderObject() as RenderBox;
              final RelativeRect position = RelativeRect.fromRect(
                Rect.fromPoints(
                  button.localToGlobal(button.size.center(Offset.zero),
                      ancestor: overlay),
                  button.localToGlobal(button.size.center(Offset.zero),
                      ancestor: overlay),
                ),
                Offset.zero & overlay.size,
              );
              _overlayEntry = showOverlay(context, position);
            } else {
              _overlayEntry.remove();
            }
          },
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Theme.of(context).focusColor,
              borderRadius: BorderRadius.all(Radius.circular(20.0)),
            ),
            child: Center(
              child: Text(
                widget.nodeName,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ));
    });
  }

  OverlayEntry showOverlay(BuildContext context, RelativeRect position) {
    final OverlayState overlayState = Overlay.of(context)!;
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: position.top,
        left: position.left,
        child: Tooltip(
          message: "",
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                border:
                    Border.all(width: 1, color: Colors.black.withOpacity(0.6)),
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(0.0),
                child: widget.tooltipContent,
              ),
            ),
          ),
        ),
      ),
    );
    overlayState.insert(overlayEntry);
    return overlayEntry;
  }
}
