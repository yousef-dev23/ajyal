import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/paginated_list_controller.dart';

/// Search box bound to a [PaginatedListController].
///
/// Typing updates `controller.search` (debounced by the controller);
/// pressing Enter searches immediately. When the controller's search is
/// cleared elsewhere (e.g. "Clear filters"), the text follows.
class ListSearchField extends StatefulWidget {
  const ListSearchField({super.key, required this.controller, this.hint});

  final PaginatedListController<dynamic> controller;
  final String? hint;

  @override
  State<ListSearchField> createState() => _ListSearchFieldState();
}

class _ListSearchFieldState extends State<ListSearchField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.controller.search.value,
  );
  late final StreamSubscription<String> _sync;

  @override
  void initState() {
    super.initState();
    _sync = widget.controller.search.listen((value) {
      if (value != _text.text) _text.text = value;
    });
    _text.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    // Rebuild only to show/hide the clear button.
    setState(() {});
  }

  @override
  void dispose() {
    _sync.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint ?? 'search'.tr;
    return TextField(
      controller: _text,
      onChanged: widget.controller.setSearch,
      onSubmitted: (_) => widget.controller.searchNow(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _text.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'clear_search'.tr,
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _text.clear();
                  widget.controller.setSearch('');
                  widget.controller.searchNow();
                },
              ),
        isDense: true,
      ),
    );
  }
}
