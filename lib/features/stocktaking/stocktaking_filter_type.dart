enum StocktakingFilterType {
  all,
  counted,
  match,
  difference,
  shortage,
  excess,
}

extension StocktakingFilterTypeX on StocktakingFilterType {
  String get label {
    switch (this) {
      case StocktakingFilterType.all:
        return 'All';
      case StocktakingFilterType.counted:
        return 'Counted';
      case StocktakingFilterType.match:
        return 'Match';
      case StocktakingFilterType.difference:
        return 'Difference';
      case StocktakingFilterType.shortage:
        return 'Shortage';
      case StocktakingFilterType.excess:
        return 'Excess';
    }
  }
}