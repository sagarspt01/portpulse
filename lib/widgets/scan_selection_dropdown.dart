// =========================
// FILE: lib/widgets/scan_selection_dropdown.dart
// =========================

import 'package:flutter/material.dart';

class ScanSelectionDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const ScanSelectionDropdown({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  static const List<String> options = [
    'Quick Scan',
    'Intense Scan',
    'OS Detection',
    'Service Version Detection',
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items: options
          .map(
            (option) =>
                DropdownMenuItem<String>(value: option, child: Text(option)),
          )
          .toList(),
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      dropdownColor: Theme.of(context).cardColor,
      style: Theme.of(context).textTheme.bodyMedium,
      icon: const Icon(Icons.arrow_drop_down),
      elevation: 4,
      isExpanded: true,
    );
  }
}
