import '../../models/enums/fault_category.dart';
import '../../models/enums/fault_priority.dart';
import 'mock_classification_rules.dart';

/// Deterministic development heuristics based only on the description.
abstract final class MockFaultClassifier {
  static final _separators = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

  static ({FaultCategory category, FaultPriority priority, bool needsReview})
  classify(String description) {
    final text = description.toLowerCase().replaceAll(_separators, ' ').trim();
    final category = _category(text);
    final (priority, contradictoryHazards) = _urgency(text);
    return (
      category: category,
      priority: priority,
      needsReview:
          category == FaultCategory.unknown ||
          priority == FaultPriority.unknown ||
          contradictoryHazards ||
          MockClassificationRules.uncertainty.hasMatch(text),
    );
  }

  static FaultCategory _category(String text) {
    final categories = <FaultCategory>{};
    final withoutSpecificEquipment = text.replaceAllMapped(
      MockClassificationRules.specificEquipment,
      (match) {
        categories.add(MockClassificationRules.specificCategory(match[0]!));
        return ' ';
      },
    );
    final remaining = withoutSpecificEquipment
        .replaceAll(MockClassificationRules.toiletContext, ' ')
        .replaceAll(MockClassificationRules.negatedPlumbingEvidence, ' ');
    for (final entry in MockClassificationRules.equipment.entries) {
      if (entry.value.hasMatch(remaining)) categories.add(entry.key);
    }
    return categories.length == 1 ? categories.single : FaultCategory.unknown;
  }

  static (FaultPriority, bool) _urgency(String text) {
    final affirmative = <String>{};
    final negated = <String>{};
    var previousEnd = 0;
    var previousNegated = false;

    for (final match in MockClassificationRules.hazard.allMatches(text)) {
      final prefix = text.substring(previousEnd, match.start);
      final connector = prefix.trim();
      final isNegated =
          MockClassificationRules.hazardNegation.hasMatch(prefix) ||
          (previousNegated && (connector == 'or' || connector == 'atau'));
      final hazard = match[0]!;
      (isNegated ? negated : affirmative).add(hazard);
      previousEnd = match.end;
      previousNegated = isNegated;
    }

    if (affirmative.isNotEmpty) {
      return (FaultPriority.high, affirmative.any(negated.contains));
    }
    if (MockClassificationRules.functionalFailure.hasMatch(text)) {
      return (FaultPriority.medium, false);
    }
    if (MockClassificationRules.cosmeticDamage.hasMatch(text)) {
      return (FaultPriority.low, false);
    }
    return (FaultPriority.unknown, false);
  }
}
