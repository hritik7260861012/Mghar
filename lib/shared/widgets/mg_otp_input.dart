import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_spacing.dart';

/// Six-box OTP input with automatic focus movement, paste support and a single
/// completion callback. Never validates the code locally beyond format: the
/// server response is the source of truth.
class MgOtpInput extends StatefulWidget {
  const MgOtpInput({
    super.key,
    required this.length,
    required this.onCompleted,
    this.onChanged,
    this.enabled = true,
    this.hasError = false,
    this.autofocus = true,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool hasError;
  final bool autofocus;

  @override
  State<MgOtpInput> createState() => MgOtpInputState();
}

class MgOtpInputState extends State<MgOtpInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  String get code =>
      _controllers.map((controller) => controller.text).join().trim();

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _focusNodes = List<FocusNode>.generate(widget.length, (_) => FocusNode());
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNodes.first.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleChanged(int index, String rawValue) {
    final digits = rawValue.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) {
      _controllers[index].text = '';
      widget.onChanged?.call(code);
      return;
    }

    if (digits.length > 1) {
      // Paste support: distribute digits across the remaining boxes.
      var cursor = index;
      for (final digit in digits.split('')) {
        if (cursor >= widget.length) break;
        _controllers[cursor].text = digit;
        cursor++;
      }
      final next = cursor.clamp(0, widget.length - 1);
      _focusNodes[next].requestFocus();
    } else {
      _controllers[index].text = digits;
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    }

    final value = code;
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      FocusScope.of(context).unfocus();
      widget.onCompleted(value);
    }
  }

  void _handleBackspace(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;
    if (_controllers[index].text.isNotEmpty || index == 0) return;
    _focusNodes[index - 1].requestFocus();
    _controllers[index - 1].clear();
    widget.onChanged?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List<Widget>.generate(widget.length, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == widget.length - 1 ? 0 : 8),
            child: Focus(
              onKeyEvent: (node, event) {
                _handleBackspace(index, event);
                return KeyEventResult.ignored;
              },
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: index == widget.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                maxLength: widget.length,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.lg,
                    horizontal: 4,
                  ),
                  enabledBorder: _border(theme, widget.hasError),
                  focusedBorder: _border(theme, widget.hasError, focused: true),
                  disabledBorder: _border(theme, widget.hasError),
                ),
                onChanged: (value) => _handleChanged(index, value),
              ),
            ),
          ),
        );
      }),
    );
  }

  OutlineInputBorder _border(
    ThemeData theme,
    bool hasError, {
    bool focused = false,
  }) {
    final color = hasError
        ? theme.colorScheme.error
        : (focused ? theme.colorScheme.primary : theme.colorScheme.outline);
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      borderSide: BorderSide(color: color, width: focused ? 1.6 : 1),
    );
  }
}
