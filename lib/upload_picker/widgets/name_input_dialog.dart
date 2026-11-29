import 'package:flutter/material.dart';

/// Reusable single-field dialog with live validation.
/// Used for: New Folder, and the Rename prompt (pre-filled suggestion).
class NameInputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String confirmText;
  final String initialValue;
  final String? Function(String value) validator;

  const NameInputDialog({
    super.key,
    required this.title,
    required this.label,
    required this.confirmText,
    required this.validator,
    this.initialValue = '',
  });

  @override
  State<NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<NameInputDialog> {
  late final TextEditingController _c;
  String? _error;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initialValue);
    // Select only the base name so the extension is kept when typing.
    final dot = widget.initialValue.lastIndexOf('.');
    _c.selection = TextSelection(
      baseOffset: 0,
      extentOffset: dot > 0 ? dot : widget.initialValue.length,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _c.text.trim();
    final err = widget.validator(v);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmText)),
      ],
    );
  }
}
