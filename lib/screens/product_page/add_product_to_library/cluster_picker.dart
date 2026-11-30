import 'package:flutter/material.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

/// One selectable row in the cluster picker sheet.
class ClusterPickerOption {
  final String value;
  final int? productCount;

  const ClusterPickerOption({
    required this.value,
    this.productCount,
  });
}

/// Searchable bottom sheet for choosing a cluster or child cluster.
Future<String?> showClusterPickerSheet(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<ClusterPickerOption> options,
  String? selectedValue,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return _ClusterPickerSheet(
        title: title,
        searchHint: searchHint,
        options: options,
        selectedValue: selectedValue,
      );
    },
  );
}

class _ClusterPickerSheet extends StatefulWidget {
  final String title;
  final String searchHint;
  final List<ClusterPickerOption> options;
  final String? selectedValue;

  const _ClusterPickerSheet({
    required this.title,
    required this.searchHint,
    required this.options,
    this.selectedValue,
  });

  @override
  State<_ClusterPickerSheet> createState() => _ClusterPickerSheetState();
}

class _ClusterPickerSheetState extends State<_ClusterPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ClusterPickerOption> get _filtered {
    final q = _query.trim();
    if (q.isEmpty) return widget.options;
    return widget.options
        .where((o) => o.value.contains(q))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final filtered = _filtered;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E6EA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    hintTextDirection: TextDirection.rtl,
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF657381)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF018A08)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: filtered.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'موردی یافت نشد',
                          style: TextStyle(color: Color(0xFF657381)),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final option = filtered[index];
                          final selected = option.value == widget.selectedValue;
                          final count = option.productCount;
                          return ListTile(
                            title: Text(
                              option.value,
                              style: TextStyle(
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected
                                    ? const Color(0xFF018A08)
                                    : Colors.black87,
                              ),
                            ),
                            subtitle: count != null
                                ? Text(
                                    '${toPersianNumber(count.toString())} محصول',
                                    style: const TextStyle(fontSize: 12),
                                  )
                                : null,
                            trailing: selected
                                ? const Icon(Icons.check, color: Color(0xFF018A08))
                                : null,
                            onTap: () => Navigator.of(context).pop(option.value),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Read-only form field that opens [showClusterPickerSheet] on tap.
class ClusterPickerField extends FormField<String> {
  ClusterPickerField({
    super.key,
    required String label,
    required String sheetTitle,
    required String searchHint,
    required List<ClusterPickerOption> options,
    String? value,
    bool enabled = true,
    super.validator,
    ValueChanged<String?>? onChanged,
  }) : super(
          initialValue: value,
          builder: (state) {
            final selected = state.value;
            final hasError = state.hasError;

            Future<void> openPicker() async {
              if (!enabled || options.isEmpty) return;
              final picked = await showClusterPickerSheet(
                state.context,
                title: sheetTitle,
                searchHint: searchHint,
                options: options,
                selectedValue: selected,
              );
              if (picked == null) return;
              state.didChange(picked);
              onChanged?.call(picked);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: enabled ? openPicker : null,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: label,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: hasError ? Colors.red : const Color(0xFFE4E7EC),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: hasError ? Colors.red : const Color(0xFF018A08),
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      suffixIcon: Icon(
                        enabled ? Icons.keyboard_arrow_down : Icons.lock_outline,
                        color: enabled
                            ? const Color(0xFF657381)
                            : Colors.grey.shade400,
                      ),
                      errorText: state.errorText,
                    ),
                    child: Text(
                      selected?.isNotEmpty == true ? selected! : 'انتخاب کنید',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 15,
                        color: selected?.isNotEmpty == true
                            ? Colors.black87
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
}
