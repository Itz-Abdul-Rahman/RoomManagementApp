enum Things {
  vegtables("Vegtables"),
  groceryItems("Grocery Items"),
  others("Others");

  final String things;
  const Things(this.things);
}

extension ConvertThings on String {
  Things toThingsEnum() {
    switch (this) {
      case 'Vegtables':
        return Things.vegtables;
      case 'Grocery Items':
        return Things.groceryItems;
      case 'Others':
        return Things.others;
      default:
        return Things.vegtables;
    }
  }
}
