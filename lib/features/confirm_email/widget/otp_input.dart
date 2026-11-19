import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'otp_box.dart';

/// The row of code boxes.
///
/// One invisible TextField sits under the boxes and does the real input, so
/// the number keyboard, paste and code autofill all work normally.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onCompleted,
  });

  final int length;

  /// Lets the screen read the code or clear it (e.g. after a wrong code).
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Called once all [length] digits are entered.
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  TextEditingController? _ownController;
  final _focusNode = FocusNode();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    // Redraw the boxes when focus moves, or when the code changes, even
    // from outside (cleared by the screen).
    _focusNode.addListener(_redraw);
    _controller.addListener(_redraw);
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_redraw);
      _controller.addListener(_redraw);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_redraw);
    _ownController?.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  void _onChanged(String code) {
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final activeIndex = min(code.length, widget.length - 1);

    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: widget.length,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              showCursor: false,
              enableInteractiveSelection: false,
              onChanged: _onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ),
        // Taps go through the boxes to the TextField underneath.
        IgnorePointer(
          // Codes read left to right, even in Arabic.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Up to 74 px per box, smaller when they don't all fit.
                // ScreenUtil values can be 0 on the first frame, hence max.
                final gap = 10.w;
                final fitting = constraints.hasBoundedWidth
                    ? (constraints.maxWidth - gap * (widget.length - 1)) /
                          widget.length
                    : 74.w;
                final size = max(0.0, min(74.w, fitting));

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    widget.length,
                    (i) => OtpBox(
                      size: size,
                      digit: i < code.length ? code[i] : null,
                      isActive: _focusNode.hasFocus && i == activeIndex,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
