import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/core/utils/app_currency.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Wrap of choice chips, one per supported language (native names).
class LanguageChips extends StatelessWidget {
  const LanguageChips({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final lang in AppLanguages.all)
          ChoiceChip(
            label: Text(
              lang.nativeName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            selected: settings.languageCode == lang.code,
            showCheckmark: false,
            onSelected: (_) => settings.setLanguage(lang.code),
          ),
      ],
    );
  }
}

/// Tile showing the active currency; opens [CurrencyPickerSheet].
class CurrencyPickerTile extends StatelessWidget {
  const CurrencyPickerTile({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final cur = settings.currency;
    final strings = settings.strings;
    return Material(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => CurrencyPickerSheet.show(context, settings),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _SymbolBadge(text: cur.shortSymbol),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.currencyLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.tokens.muted,
                      ),
                    ),
                    Text(
                      '${cur.code} · ${cur.name}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronDown, size: 18, color: context.tokens.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class CurrencyPickerSheet extends StatelessWidget {
  const CurrencyPickerSheet({super.key, required this.settings});

  final SettingsController settings;

  static Future<void> show(BuildContext context, SettingsController settings) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CurrencyPickerSheet(settings: settings),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = settings.strings;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                strings.currencyPickTitle,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                strings.currencyHint,
                style: TextStyle(fontSize: 12.5, color: context.tokens.muted),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final AppCurrency cur in AppCurrencies.all)
                    ListTile(
                      leading: _SymbolBadge(text: cur.shortSymbol),
                      title: Text(
                        cur.code,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(cur.name),
                      trailing: settings.currencyCode == cur.code
                          ? Icon(Icons.check_circle, color: context.colors.primary)
                          : null,
                      onTap: () {
                        settings.setCurrency(cur.code);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with both pickers, used from onboarding.
class LocalePickerSheet extends StatelessWidget {
  const LocalePickerSheet({super.key, required this.settings});

  final SettingsController settings;

  static Future<void> show(BuildContext context, SettingsController settings) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) => LocalePickerSheet(settings: settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = settings.strings;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.languageAndCurrency,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            LanguageChips(settings: settings),
            const SizedBox(height: 18),
            CurrencyPickerTile(settings: settings),
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 44),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: text.length > 2 ? 12 : 16,
          fontWeight: FontWeight.w900,
          color: context.colors.primary,
        ),
      ),
    );
  }
}
