import 'package:material_ui/material_ui.dart';

/// A labelled dropdown that keeps MGARH's input styling consistent without
/// relying on deprecated `DropdownButtonFormField.value` behaviour.
class MgDropdown<T> extends StatelessWidget {
  const MgDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.errorText,
    this.hint,
    this.enabled = true,
    this.prefixIcon,
  });

  final String label;
  final List<MgDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final T? value;
  final String? errorText;
  final String? hint;
  final bool enabled;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValue = items.any((item) => item.value == value);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
        enabled: enabled,
      ),
      isEmpty: !hasValue,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: hasValue ? value : null,
          isExpanded: true,
          isDense: true,
          hint: hint == null
              ? null
              : Text(hint!, style: theme.textTheme.bodyMedium),
          icon: const Icon(Icons.expand_more, size: 20),
          style: theme.textTheme.bodyLarge,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item.value,
                  child: Text(item.label, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(growable: false),
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}

class MgDropdownItem<T> {
  const MgDropdownItem({required this.value, required this.label});

  final T value;
  final String label;
}

class MgChoiceChips<T> extends StatelessWidget {
  const MgChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.labelBuilder,
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String Function(T option)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options
          .map(
            (option) => ChoiceChip(
              label: Text(labelBuilder?.call(option) ?? option.toString()),
              selected: option == selected,
              onSelected: (_) => onSelected(option),
            ),
          )
          .toList(growable: false),
    );
  }
}
