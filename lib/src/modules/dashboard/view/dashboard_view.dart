import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:room_mates/src/modules/dashboard/widgets/pie_chart_view.dart';
import 'package:room_mates/src/modules/expenses/controller/expenses_controller.dart';
import '/src/src.dart';

class Dashboard extends ConsumerStatefulWidget {
  // final String? uid;
  const Dashboard({
    // this.uid,
    super.key,
  });

  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  String? uid;
  UserModel? user;
  List<ExpenseModel> myExpences = [];
  List<UserExpenseSummary> summary = [];
  DateTime selectedDate = DateTime.now();
  double myExpencesValue = 0;
  bool isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  _init() async {
    isLoaded = false;
    uid = getStringAsync("uid");
    user = ref.read(userProviderController);
    if (ref.read(expenseControllerProvider.notifier).summaryList.isEmpty) {
      summary = await ref
          .read(expenseControllerProvider.notifier)
          .getMonthlyExpenseSummary(date: DateTime.now());
    } else {
      summary = ref.read(expenseControllerProvider.notifier).summaryList;
    }
    if (mounted) {
      isLoaded = true;
      setState(() {});
    }
  }

  Future<void> monthPicker(BuildContext contexto) async {
    return showMonthPicker(
      context: contexto,
      firstDate: DateTime(DateTime.now().year - 5, 5),
      lastDate: DateTime(DateTime.now().year + 8, 9),
      initialDate: selectedDate,
      selectableMonthPredicate: (DateTime val) => val.month.isEven,
      selectableYearPredicate: (int year) => year.isEven,
      monthStylePredicate: (DateTime val) {
        if (val.month == 4) {
          return TextButton.styleFrom(
            backgroundColor: Colors.yellow[700],
            textStyle: const TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.bold,
            ),
          );
        }
        return null;
      },
      yearStylePredicate: (int val) {
        if (val == 2022) {
          return TextButton.styleFrom(
            backgroundColor: Colors.yellow[700],
            textStyle: const TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.bold,
            ),
          );
        }
        return null;
      },
      monthPickerDialogSettings: MonthPickerDialogSettings(
        dialogSettings: const PickerDialogSettings(verticalScrolling: false),
        headerSettings: const PickerHeaderSettings(
          headerCurrentPageTextStyle: TextStyle(
            fontSize: 14,
            color: Colors.black,
          ),
          headerSelectedIntervalTextStyle: TextStyle(fontSize: 16),
          headerIconsColor: Colors.white,
        ),
        actionBarSettings: PickerActionBarSettings(
          confirmWidget: Text(
            'This one!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo[300],
            ),
          ),
          cancelWidget: Text(
            'Cancel',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red[900],
            ),
          ),
        ),
      ),
    ).then((DateTime? date) {
      if (date != null) {
        setState(() {
          selectedDate = date;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    summary = ref.watch(expenseControllerProvider.notifier).summaryList;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: EdgeInsets.all(12),
          child:
              isLoaded
                  ? SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                offset: Offset(2, 3),
                                color: Colors.grey,
                                blurRadius: 3,
                              ),
                            ],
                          ),

                          padding: EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    user!.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    DateFormat.yMMMEd().format(DateTime.now()),
                                  ),
                                ],
                              ),
                              Divider(color: Colors.grey),
                            ],
                          ),
                        ),
                        10.height,
                        const TodayMealsCard(),
                        10.height,
                        Container(
                          width: context.width(),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                offset: Offset(2, 4),
                                color: Colors.grey,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Filter Expense",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      return showMonthPicker(
                                        context: context,
                                        firstDate: DateTime(
                                          DateTime.now().year - 5,
                                          5,
                                        ),
                                        lastDate: DateTime(
                                          DateTime.now().year + 8,
                                          9,
                                        ),
                                        initialDate: selectedDate,
                                        monthPickerDialogSettings: MonthPickerDialogSettings(
                                          dateButtonsSettings:
                                              PickerDateButtonsSettings(
                                                selectedDateRadius: 2,
                                                selectedMonthBackgroundColor:
                                                    AppColorConstants
                                                        .scaffoldBackgroundColor,
                                              ),
                                          dialogSettings: PickerDialogSettings(
                                            dialogBackgroundColor: Colors.white,
                                            verticalScrolling: false,
                                          ),
                                          headerSettings:
                                              const PickerHeaderSettings(
                                                headerBackgroundColor:
                                                    AppColorConstants
                                                        .canvasColor,
                                                headerCurrentPageTextStyle:
                                                    TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.white,
                                                    ),
                                                headerSelectedIntervalTextStyle:
                                                    TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                headerIconsColor: Colors.white,
                                              ),
                                          actionBarSettings: PickerActionBarSettings(
                                            customDivider: Divider(
                                              color: Colors.grey,
                                            ),
                                            confirmWidget: Container(
                                              margin: EdgeInsets.symmetric(
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColorConstants
                                                        .scaffoldBackgroundColor,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),

                                              padding: EdgeInsets.all(5),
                                              child: Text(
                                                "Pick",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            cancelWidget: Container(
                                              margin: EdgeInsets.symmetric(
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColorConstants
                                                        .scaffoldBackgroundColor,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),

                                              padding: EdgeInsets.all(5),
                                              child: Text(
                                                "Cancel",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ).then((DateTime? date) async {
                                        if (date != null) {
                                          summary = await ref
                                              .read(
                                                expenseControllerProvider
                                                    .notifier,
                                              )
                                              .getMonthlyExpenseSummary(
                                                date: date,
                                              );
                                          setState(() {});
                                        }
                                      });
                                    },

                                    icon: Icon(Icons.calendar_month),
                                  ),
                                ],
                              ),
                              ExpensePieChartFancy(summary: summary),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                  : const AppShimmer(itemCount: 3),
        ),
      ),
    );
  }
}

class TodayMealsCard extends StatelessWidget {
  const TodayMealsCard({super.key});

  DateTime _mondayOf(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
  ).subtract(Duration(days: date.weekday - 1));

  String _weekId(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final weekStart = _mondayOf(today);
    final day = MealPlanModel.dayKeys[today.weekday - 1];
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance
              .collection(DbConstants.mealPlans)
              .doc(_weekId(weekStart))
              .snapshots(),
      builder: (context, snapshot) {
        final plan =
            snapshot.data?.exists == true
                ? MealPlanModel.fromMap(
                  snapshot.data!.data()!,
                  _weekId(weekStart),
                )
                : MealPlanModel.empty(weekStart, _weekId(weekStart));
        return Card(
          elevation: 2,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's meals",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Divider(color: Colors.grey),
                const SizedBox(height: 8),
                for (final meal in MealPlanModel.mealKeys)
                  _TodayMealRow(
                    label: '${meal[0].toUpperCase()}${meal.substring(1)}',
                    value: plan.mealFor(day, meal),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayMealRow extends StatelessWidget {
  final String label;
  final String value;
  const _TodayMealRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'Not planned yet' : value,
            style: const TextStyle(color: Colors.black),
          ),
        ),
      ],
    ),
  );
}
