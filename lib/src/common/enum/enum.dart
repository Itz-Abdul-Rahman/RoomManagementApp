enum ExpenseType {
  vegtables("Vegtables"),
  groceryItems("Grocery Items"),
  others("Others");

  final String things;
  const ExpenseType(this.things);
}

extension ConvertThings on String {
  ExpenseType toExpenseTypeEnum() {
    switch (this) {
      case 'Vegtables':
        return ExpenseType.vegtables;
      case 'Grocery Items':
        return ExpenseType.groceryItems;
      case 'Others':
        return ExpenseType.others;
      default:
        return ExpenseType.vegtables;
    }
  }
}

enum UserType {
  admin("Admin"),
  user("User");

  final String userType;
  const UserType(this.userType);
}

extension ConvertUserType on String {
  UserType toUserTypeEnum() {
    switch (this) {
      case 'Admin':
        return UserType.admin;
      case 'User':
        return UserType.user;

      default:
        return UserType.user;
    }
  }
}
