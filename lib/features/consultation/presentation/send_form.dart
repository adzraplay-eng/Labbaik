import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/labbaik_button.dart';

/// A text box and its "Kirim" button, for a question or a reply. A send that
/// fails or gets no answer keeps the text.
class SendForm extends StatefulWidget {
  const SendForm({
    super.key,
    required this.label,
    required this.maxLength,
    required this.send,
    required this.onSent,
    this.header = const [],
    this.footer = const [],
    this.hint,
  });

  final String label;
  final int maxLength;
  final Future<void> Function(String text) send;
  final VoidCallback onSent;

  /// Extra fields above and below the text box, validated and saved with it.
  final List<Widget> header;
  final List<Widget> footer;

  /// Shown inside the empty text box.
  final String? hint;

  @override
  State<SendForm> createState() => _SendFormState();
}

class _SendFormState extends State<SendForm> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final length = value!.trim().length;
    if (length == 0) return 'Tulis dulu pesanmu.';
    if (length > widget.maxLength) {
      return 'Maksimal ${widget.maxLength} karakter.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      // Longer than Firestore's own 30 seconds, so its answer comes first.
      await widget.send(_text.text).timeout(const Duration(seconds: 35));
    } on TimeoutException {
      // It may still arrive, so do not invite a blind second send.
      error =
          'Belum ada kabar dari server. Periksa daftar pertanyaanmu sebelum '
          'mengirim lagi.';
    } catch (_) {
      error = 'Belum terkirim. Periksa internet, lalu coba lagi.';
    }
    if (!mounted) {
      // The page was left meanwhile; a failure must still be told.
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) {
      _text.clear();
      widget.onSent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...widget.header,
          TextFormField(
            controller: _text,
            readOnly: _busy,
            validator: _validate,
            minLines: 4,
            maxLines: 10,
            maxLength: widget.maxLength,
            // Over the limit is shown and refused, never cut off unnoticed.
            maxLengthEnforcement: MaxLengthEnforcement.none,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: widget.label,
              alignLabelWithHint: true,
              hintText: widget.hint,
              hintMaxLines: 4,
              floatingLabelBehavior: widget.hint == null
                  ? null
                  : FloatingLabelBehavior.always,
            ),
          ),
          ...widget.footer,
          const SizedBox(height: AppSpacing.md),
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          LabbaikButton(label: 'Kirim', isLoading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}
