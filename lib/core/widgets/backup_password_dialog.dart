import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Result of the "set backup password" dialog.
sealed class BackupPasswordChoice {
  const BackupPasswordChoice();
}

class BackupPasswordSet extends BackupPasswordChoice {
  const BackupPasswordSet(this.password);
  final String password;
}

class BackupPasswordRemoved extends BackupPasswordChoice {
  const BackupPasswordRemoved();
}

class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog._({
    required this.strings,
    required this.enterMode,
    this.wrongAttempt = false,
    this.hasExisting = false,
  });

  final AppStrings strings;

  /// true = asking for the password to open a backup file during restore.
  final bool enterMode;
  final bool wrongAttempt;
  final bool hasExisting;

  /// Asks for a password to open an encrypted backup. `null` = cancelled.
  static Future<String?> ask(
    BuildContext context, {
    required AppStrings strings,
    bool wrongAttempt = false,
  }) async {
    final res = await showDialog<Object?>(
      context: context,
      builder: (_) => BackupPasswordDialog._(
        strings: strings,
        enterMode: true,
        wrongAttempt: wrongAttempt,
      ),
    );
    return res is String ? res : null;
  }

  /// Sets / changes / removes the backup password. `null` = cancelled.
  static Future<BackupPasswordChoice?> configure(
    BuildContext context, {
    required AppStrings strings,
    required bool hasExisting,
  }) async {
    final res = await showDialog<Object?>(
      context: context,
      builder: (_) => BackupPasswordDialog._(
        strings: strings,
        enterMode: false,
        hasExisting: hasExisting,
      ),
    );
    return res is BackupPasswordChoice ? res : null;
  }

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _ctrl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final s = widget.strings;
    final text = _ctrl.text;
    if (widget.enterMode) {
      if (text.isEmpty) {
        setState(() => _error = s.backupPasswordEmpty);
        return;
      }
      Navigator.of(context).pop(text);
      return;
    }
    if (text.trim().length < 4) {
      setState(() => _error = s.backupPasswordTooShort);
      return;
    }
    Navigator.of(context).pop(BackupPasswordSet(text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final tokens = context.tokens;
    final errorText =
        _error ?? (widget.wrongAttempt ? s.backupPasswordWrong : null);

    return AlertDialog(
      icon: Icon(LucideIcons.keyRound, color: context.colors.primary),
      title: Text(
        widget.enterMode ? s.backupPasswordAskTitle : s.backupPasswordTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.enterMode ? s.backupPasswordAskBody : s.backupPasswordWarn,
            style: TextStyle(fontSize: 13, color: tokens.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            obscureText: _obscure,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: s.backupPasswordLabel,
              errorText: errorText,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Icons.visibility : Icons.visibility_off,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (!widget.enterMode && widget.hasExisting)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(const BackupPasswordRemoved()),
            child: Text(
              s.backupPasswordRemoveBtn,
              style: TextStyle(color: tokens.absent),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.enterMode ? s.confirm : s.save),
        ),
      ],
    );
  }
}
