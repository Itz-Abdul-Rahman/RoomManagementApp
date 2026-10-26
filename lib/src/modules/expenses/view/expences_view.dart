import 'package:intl/intl.dart';
import 'package:room_mates/src/modules/expenses/controller/expenses_controller.dart';

import '/src/src.dart';

class ExpencesView extends ConsumerStatefulWidget {
  const ExpencesView({super.key});

  @override
  ConsumerState<ExpencesView> createState() => _ExpencesViewState();
}

class _ExpencesViewState extends ConsumerState<ExpencesView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  List<ExpenseModel>? expenses;
  List<ExpenseWithUser> expenceWithUsers = [];
  List<ExpenseWithUser> filteredExpenceWithUsers = [];
  bool isLoaded = false;
  bool isSearch = false;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _init();
  }

  _init() async {
    isLoaded = false;
    expenceWithUsers =
        await ref
            .read(expenseControllerProvider.notifier)
            .fetchAllExpensesWithUsers();
    filteredExpenceWithUsers = expenceWithUsers;
    if (mounted) {
      isLoaded = true;
      setState(() {});
    }
  }

  fetchCurrentExpense() async {
    await ref.read(expenseControllerProvider.notifier).fetchAllExpenses();
    expenceWithUsers = ref.read(expenseControllerProvider);
    filteredExpenceWithUsers = expenceWithUsers;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    expenceWithUsers = ref.watch(expenseControllerProvider);
    if (!isSearch) {
      filteredExpenceWithUsers =
          expenceWithUsers.isEmpty ? [] : expenceWithUsers;
    }
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: EdgeInsets.all(12),
          child:
              isLoaded
                  ? Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          spacing: 5,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AppTextField(
                                textFieldType: TextFieldType.OTHER,
                                onTap: () {
                                  isSearch = true;
                                  setState(() {});
                                },
                                decoration: InputDecoration(
                                  fillColor: Colors.white,
                                  filled: true,
                                  label: Text("Search"),
                                  prefixIcon: Icon(Icons.search),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: Colors.grey),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: Colors.grey),
                                  ),
                                ),
                                onChanged: (value) {
                                  filteredExpenceWithUsers =
                                      expenceWithUsers
                                          .where(
                                            (e) => e.user.name
                                                .toLowerCase()
                                                .contains(value.toLowerCase()),
                                            //      &&
                                            // e.expense.rate
                                            //     .toString()
                                            //     .contains(value),
                                          )
                                          .toList();
                                  setState(() {});
                                },
                              ),
                            ),
                            SpinningIconButton(
                              controller: _animationController,
                              iconData: Icons.sync,
                              onPressed: () async {
                                _animationController.repeat();
                                fetchCurrentExpense();
                                _animationController.forward(
                                  from: _animationController.value,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: ListView.builder(
                            itemCount: filteredExpenceWithUsers.length,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              ExpenseWithUser expenseWithUser =
                                  filteredExpenceWithUsers[index];
                              return Container(
                                padding: EdgeInsets.all(12),
                                margin: EdgeInsets.symmetric(vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.shade300,
                                      spreadRadius: 1,
                                      blurRadius: 2,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  spacing: 5,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          expenseWithUser.user.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        Text(
                                          expenseWithUser
                                                  .expense
                                                  .dateOfPurchase
                                                  .isToday
                                              ? "Today"
                                              : expenseWithUser
                                                  .expense
                                                  .dateOfPurchase
                                                  .isYesterday
                                              ? "YesterDay"
                                              : DateFormat.yMMMEd().format(
                                                expenseWithUser
                                                    .expense
                                                    .dateOfPurchase,
                                              ),
                                        ),
                                      ],
                                    ),

                                    Row(
                                      spacing: 10,
                                      children: [
                                        Text(
                                          "${expenseWithUser.expense.expenseType.things} -",
                                        ),
                                        Text(
                                          "₹ ${expenseWithUser.expense.rate.toString()}",
                                        ),
                                      ],
                                    ),
                                    if (expenseWithUser
                                            .expense
                                            .description
                                            ?.isNotEmpty ==
                                        true) ...[
                                      Divider(color: Colors.grey),
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: "Note :",
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            WidgetSpan(
                                              child: SizedBox(width: 10),
                                            ),
                                            TextSpan(
                                              text:
                                                  expenseWithUser
                                                      .expense
                                                      .description,
                                              style: TextStyle(
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  )
                  : const AppShimmer(itemCount: 4),
        ),
        floatingActionButton: FloatingActionButton.small(
          backgroundColor: AppColorConstants.scaffoldBackgroundColor,
          onPressed: () async {
            final res = await context.push<bool>(RouterConstants.addExpense);
            if (res == true) {
              filteredExpenceWithUsers = expenceWithUsers;
              setState(() {});
            }
          },
          child: Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class SpinningIconButton extends AnimatedWidget {
  final VoidCallback onPressed;
  final IconData? iconData;
  final AnimationController controller;
  const SpinningIconButton({
    super.key,
    required this.controller,
    this.iconData,
    required this.onPressed,
  }) : super(listenable: controller);

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation = CurvedAnimation(
      parent: controller,
      // Use whatever curve you would like, for more details refer to the Curves class
      curve: Curves.linearToEaseOut,
    );

    return RotationTransition(
      turns: animation,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColorConstants.actionColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(Icons.sync, color: Colors.white),
        ),
      ),
    );
  }
}
