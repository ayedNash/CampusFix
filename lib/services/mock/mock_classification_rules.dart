import '../../models/enums/fault_category.dart';

/// Bounded English and Malay vocabulary for the development classifier.
abstract final class MockClassificationRules {
  // Check the longest specific phrases before overlapping generic equipment.
  static final specificEquipment = _words(
    r'ceiling fan mounting brackets?|kipas siling punya pendakap|'
    r'pendakap kipas siling|toilet doors?|pintu tandas|'
    r'toilet lights?|lampu tandas|ceiling lights?|ceiling lamps?|lampu siling|'
    r'ceiling fans?|kipas siling|'
    r'air conditioners?|air conditioning|penghawa dingin|penyaman udara',
  );

  static FaultCategory specificCategory(String phrase) => switch (phrase) {
    'ceiling fan mounting bracket' ||
    'ceiling fan mounting brackets' ||
    'kipas siling punya pendakap' ||
    'pendakap kipas siling' ||
    'toilet door' ||
    'toilet doors' ||
    'pintu tandas' => FaultCategory.facilities,
    _ => FaultCategory.electrical,
  };

  static final toiletContext = _words(
    r'(?:in|inside|at|near|di|dalam|berhampiran) (?:(?:the|a) )?(?:toilets?|tandas)'
    r'(?! (?:that )?(?:is |are )?(?:blocked|clogged|leak(?:ing|s)?|tersumbat|bocor))',
  );

  // These phrases deny plumbing evidence without removing other fault mentions.
  static final negatedPlumbingEvidence = _words(
    r'(?:no|without) water leakage|(?:tiada|tidak ada|tak ada) kebocoran air',
  );

  static final equipment = Map<FaultCategory, RegExp>.unmodifiable({
    FaultCategory.electrical: _words(
      r'lights?|lamps?|electrical switch(?:es)?|switch covers?|sockets?|wiring|'
      r'power outages?|electrical faults?|lampu|suis|soket|wayar|'
      r'pendawaian|elektrik|kipas|bekalan elektrik',
    ),
    FaultCategory.plumbing: _words(
      r'(?:water )?pipes?|taps?|faucets?|sinks?|toilets?|'
      r'blocked drains?|water leakage|leaking pipes?|'
      r'paip|pili|sinki|tandas|longkang tersumbat|kebocoran air',
    ),
    FaultCategory.facilities: _words(
      r'chairs?|tables?|doors?|windows?|ceilings?|walls?|floors?|'
      r'furniture|tiles?|kerusi|meja|pintu|tingkap|siling|dinding|'
      r'lantai|perabot|jubin',
    ),
  });

  static final hazard = _words(
    r'sparks?|burning smells?|electric shocks?|exposed live wir(?:ing|es?)|'
    r'(?:(?:active|actively) )?flooding|collapsing ceiling|ceiling (?:is )?collapsing|'
    r'fires?(?! (?:doors?|alarms?|extinguishers?|exits?|drills?))|'
    r'percikan api|bau hangit|renjatan elektrik|wayar hidup terdedah|'
    r'banjir|siling runtuh|kebakaran',
  );

  static final hazardNegation = RegExp(
    r'(?:^| )(?:no|no signs? of|without|not|tiada|'
    r'tidak ada|tak ada|tidak berlaku|tak berlaku) $',
  );

  static final functionalFailure = _words(
    r'not working|stopped working|continuous leakage|leaking continuously|'
    r'blocked drains?|cannot be used|malfunctioning|'
    r'tidak berfungsi|tak berfungsi|bocor berterusan|tersumbat|'
    r'tidak boleh digunakan|tak boleh digunakan',
  );

  static final cosmeticDamage = _words(
    r'minor (?:cosmetic )?scratch(?:es)?|faded paint|cosmetic damage|minor cosmetic defects?|'
    r'calar kecil|cat pudar|kerosakan kosmetik|kerosakan kecil',
  );

  static final uncertainty = _words(
    r'maybe|possibly|not sure|unclear|mungkin|tidak pasti|tak pasti|tidak jelas',
  );

  static RegExp _words(String phrases) => RegExp('(?<!\\S)(?:$phrases)(?!\\S)');
}
