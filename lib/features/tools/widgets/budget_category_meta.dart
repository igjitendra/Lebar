import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class BudgetCategoryMeta {
  const BudgetCategoryMeta._();

  static IconData icon(BudgetCategory cat) => switch (cat) {
    BudgetCategory.foodRation => LucideIcons.utensils,
    BudgetCategory.rentRoom => LucideIcons.house,
    BudgetCategory.transport => LucideIcons.bus,
    BudgetCategory.billsRecharge => LucideIcons.zap,
    BudgetCategory.health => LucideIcons.heartPulse,
    BudgetCategory.familyHome => LucideIcons.users,
    BudgetCategory.shopping => LucideIcons.shoppingBag,
    BudgetCategory.savings => LucideIcons.piggyBank,
    BudgetCategory.salary => LucideIcons.wallet,
    BudgetCategory.extraIncome => LucideIcons.badgeIndianRupee,
    BudgetCategory.other => LucideIcons.tag,
  };

  static Color color(
    BudgetCategory cat,
    ColorScheme scheme,
    AppTokens tokens,
  ) => switch (cat) {
    BudgetCategory.foodRation => const Color(0xFF16A34A),
    BudgetCategory.rentRoom => const Color(0xFF2563EB),
    BudgetCategory.transport => const Color(0xFFD97706),
    BudgetCategory.billsRecharge => const Color(0xFF7C3AED),
    BudgetCategory.health => const Color(0xFFDC2626),
    BudgetCategory.familyHome => const Color(0xFF0891B2),
    BudgetCategory.shopping => const Color(0xFFDB2777),
    BudgetCategory.savings => tokens.present,
    BudgetCategory.salary => tokens.present,
    BudgetCategory.extraIncome => scheme.primary,
    BudgetCategory.other => tokens.muted,
  };
}
