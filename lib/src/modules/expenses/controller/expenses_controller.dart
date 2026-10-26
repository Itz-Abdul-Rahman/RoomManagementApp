import '/src/src.dart';

final expenseControllerProvider =
    StateNotifierProvider<ExpenseController, List<ExpenseWithUser>>((ref) {
      return ExpenseController();
    });

class ExpenseController extends StateNotifier<List<ExpenseWithUser>> {
  ExpenseController() : super([]);
  final CollectionReference expensesRef = FirebaseFirestore.instance.collection(
    DbConstants.expenses,
  );
  final CollectionReference usersRef = FirebaseFirestore.instance.collection(
    DbConstants.users,
  );
  List<ExpenseModel> expenses = [];
  List<UserExpenseSummary> summaryList = [];

  Future<List<ExpenseModel>> fetchAllExpenses() async {
    try {
      final snapshot =
          await expensesRef.orderBy('dateOfPurchase', descending: true).get();
      if (snapshot.docs.isEmpty) {
        expenses = [];
        summaryList = [];
        state = [];
        return expenses;
      }

      expenses =
          snapshot.docs
              .map(
                (doc) => ExpenseModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();

      await getMonthlyExpenseSummary(date: DateTime.now());

      return expenses;
    } catch (e) {
      toast("Failed to load expenses: $e");
      log(e);
      return expenses;
    }
  }

  Future<bool> createExpense(ExpenseModel expense) async {
    try {
      final docRef = await expensesRef.add(expense.toMap());
      expenses.add(expense.copyWith(id: docRef.id));
      await fetchAllExpensesWithUsers();
      getMonthlyExpenseSummary(date: DateTime.now());
      toast("Expense added successfully");
      return true;
    } catch (e) {
      toast("Failed to add expense: $e");
      return false;
    }
  }

  // Future<bool> updateExpense(ExpenseModel expense) async {
  //   if (expense.id == null) {
  //     toast("Expense ID missing");
  //     return false;
  //   }
  //   try {
  //     final updated = expense.copyWith(updatedAt: DateTime.now());
  //     await expensesRef.doc(expense.id).update(updated.toMap());
  //     state = [
  //       for (final e in state)
  //         if (e.id == expense.id) updated else e,
  //     ];
  //     toast("Expense updated successfully");
  //     return true;
  //   } catch (e) {
  //     toast("Update failed: $e");
  //     return false;
  //   }
  // }

  // Future<bool> deleteExpense(String id) async {
  //   try {
  //     await expensesRef.doc(id).delete();
  //     // state = state.where((e) => e.id != id).toList();
  //     toast("Expense deleted");
  //     return true;
  //   } catch (e) {
  //     toast("Failed to delete expense");
  //     return false;
  //   }
  // }

  Future<List<ExpenseWithUser>> fetchAllExpensesWithUsers() async {
    List<ExpenseWithUser> result = [];

    try {
      final usersSnapshot = await usersRef.get();
      final usersMap = {
        for (var doc in usersSnapshot.docs)
          doc.id: UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
      };
      // if (expenses.isEmpty) {
      await fetchAllExpenses();
      // }

      for (var expense in expenses) {
        final userId = expense.userId;

        if (usersMap.containsKey(userId)) {
          result.add(
            ExpenseWithUser(expense: expense, user: usersMap[userId]!),
          );
        }
      }
      state = result;
      return result;
    } catch (e) {
      log("Error joining expense + user: $e");
      return [];
    }
  }

  Future<List<UserExpenseSummary>> getMonthlyExpenseSummary({
    required DateTime date,
  }) async {
    try {
      final start = DateTime(date.year, date.month, 1);
      final end = DateTime(date.year, date.month + 1, 1);

      // Fetch expenses of selected month
      final querySnapshot =
          await expensesRef
              .where('dateOfPurchase', isGreaterThanOrEqualTo: start)
              .where('dateOfPurchase', isLessThan: end)
              .get();

      if (querySnapshot.docs.isEmpty) {
        summaryList = [];
        return summaryList;
      }

      // Group by userId
      Map<String, double> userTotals = {};
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final userId = data['userId'];
        final amount = (data['rate'] ?? 0).toDouble();

        userTotals[userId] = (userTotals[userId] ?? 0) + amount;
      }

      // Fetch user details for each userId
      summaryList = [];
      for (var entry in userTotals.entries) {
        final userDoc =
            await usersRef.doc(entry.key).get()
                as DocumentSnapshot<Map<String, dynamic>>;

        final userName = userDoc.data()?['name'] ?? "Unknown User";
        final avatarUrl = userDoc.data()?["avatarUrl"] ?? "";
        summaryList.add(
          UserExpenseSummary(
            userId: entry.key,
            userName: userName,
            totalAmount: entry.value,
            avatarUrl: avatarUrl,
          ),
        );
      }
      return summaryList;
    } catch (e) {
      print("Error fetching summary: $e");
      return [];
    }
  }
}
