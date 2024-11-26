import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
typedef OnToggle = void Function(int index);
class ToggleSwitch extends StatefulWidget {
  final Color activeBgColor;
  final Color activeTextColor;
  final Color inactiveBgColor;
  final Color inactiveTextColor;
  final List<String> labels;
  final double cornerRadius;
  final OnToggle onToggle;
  final int initialLabelIndex;
  final double minWidth;
  final List<IconData> icons;
  // final List<Color> activeColors;
  ToggleSwitch({
    Key? key,
    required this.activeBgColor,
    required this.activeTextColor,
    required this.inactiveBgColor,
    required this.inactiveTextColor,
    required this.labels,
    required this.onToggle,
    this.cornerRadius = 8.0,
    this.initialLabelIndex = 0,
    this.minWidth = 72,
    required this.icons,
  }) : super(key: key);
  @override
  _ToggleSwitchState createState() => _ToggleSwitchState();
}
class _ToggleSwitchState extends State<ToggleSwitch>
    with AutomaticKeepAliveClientMixin<ToggleSwitch> {
  late int current;
  @override
  void initState() {
    current = widget.initialLabelIndex;
    super.initState();
  }
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
        width: widget.labels.length * widget.minWidth,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.cornerRadius),
          child: Container(
            height: 40,
            width: widget.labels.length * widget.minWidth,
            color: widget.inactiveBgColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.labels.length * 2 - 1, (index) {
                final active = index ~/ 2 == current;
                final textColor =
                    active ? widget.activeTextColor : widget.inactiveTextColor;
                var bgColor = Colors.transparent;
                if (active) {
                  bgColor = widget.activeBgColor;
                }
                if (index % 2 == 1) {
                  final activeDivider = active || index ~/ 2 == current - 1;
                  return Container(
                    width: 1,
                    color:
                        activeDivider ? widget.activeBgColor : Colors.white30,
                    margin:
                        EdgeInsets.symmetric(vertical: activeDivider ? 0 : 8),
                  );
                } else {
                  return Expanded(
                      child: GestureDetector(
                    onTap: () => _handleOnTap(index ~/ 2),
                    child: Container(
                      constraints: BoxConstraints(minWidth: widget.minWidth),
                      alignment: Alignment.center,
                      color: bgColor,
                      child: widget.icons == null || widget.icons.length == 0
                          ? Text(tr(widget.labels[index ~/ 2]),maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, color: textColor))
                          : Row(
                              children: <Widget>[
                                Icon(widget.icons[index ~/ 2],
                                    color: textColor, size: 17.0),
                                Padding(
                                    padding: const EdgeInsets.only(left: 5.0),
                                    child: Text(widget.labels[index ~/ 2],
                                        style: TextStyle(color: textColor)))
                              ],
                            ),
                    ),
                  ));
                }
              }),
            ),
          ),
        ));
  }
  void _handleOnTap(int index) async {
    setState(() => current = index);
    if (widget.onToggle != null) {
      widget.onToggle(index);
    }
  }
}
