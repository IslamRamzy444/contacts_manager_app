import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:flutter/material.dart';

/// Search field. It only reports the raw text: debouncing and stale-response
/// handling are the view model's job. It is stateful just to own (and
/// dispose) its [TextEditingController].
class ContactsSearchBar extends StatefulWidget {
  final ValueChanged<String> onChanged;

  const ContactsSearchBar({super.key, required this.onChanged});

  @override
  State<ContactsSearchBar> createState() => _ContactsSearchBarState();
}

class _ContactsSearchBarState extends State<ContactsSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: UiConstants.searchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              tooltip: UiConstants.clearSearch,
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
              },
            );
          },
        ),
      ),
    );
  }
}
