import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../core/theme/glassmorphism.dart';
import '../../../../core/theme/app_theme.dart';

/// Search bar for tasks
class TaskSearchBar extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  const TaskSearchBar({
    super.key,
    required this.onChanged,
    required this.onClose,
  });

  @override
  State<TaskSearchBar> createState() => _TaskSearchBarState();
}

class _TaskSearchBarState extends State<TaskSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(Icons.search, color: context.textSecondaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: widget.onChanged,
              style: TextStyle(color: context.textColor),
              decoration: InputDecoration(
                hintText: l10n.searchTasks,
                hintStyle: TextStyle(color: context.textSecondaryColor),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
              },
              color: context.textSecondaryColor,
            ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: widget.onClose,
            color: context.textSecondaryColor,
          ),
        ],
      ),
    );
  }
}
