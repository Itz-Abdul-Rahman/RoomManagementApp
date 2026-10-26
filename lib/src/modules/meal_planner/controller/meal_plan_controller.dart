import 'dart:async';
import '/src/src.dart';

final mealPlanControllerProvider =
    StateNotifierProvider<MealPlanController, MealPlanModel?>((ref) {
      return MealPlanController();
    });

class MealPlanController extends StateNotifier<MealPlanModel?> {
  MealPlanController() : super(null);

  final CollectionReference<Map<String, dynamic>> _plans = FirebaseFirestore
      .instance
      .collection(DbConstants.mealPlans);
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  void watchWeek(DateTime weekStart) {
    final normalizedWeek = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    );
    final weekId = _weekId(normalizedWeek);
    _subscription?.cancel();
    state = MealPlanModel.empty(normalizedWeek, weekId);
    _subscription = _plans.doc(weekId).snapshots().listen((snapshot) {
      state =
          snapshot.exists
              ? MealPlanModel.fromMap(snapshot.data()!, weekId)
              : MealPlanModel.empty(normalizedWeek, weekId);
    });
  }

  Future<bool> updateMeal({
    required DateTime weekStart,
    required String day,
    required String meal,
    required String value,
  }) async {
    final weekId = _weekId(weekStart);
    try {
      await _plans.doc(weekId).set({
        'weekStart': Timestamp.fromDate(weekStart),
        'days': {
          day: {meal: value.trim()},
        },
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      toast('Unable to save the meal plan.');
      return false;
    }
  }

  String _weekId(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
