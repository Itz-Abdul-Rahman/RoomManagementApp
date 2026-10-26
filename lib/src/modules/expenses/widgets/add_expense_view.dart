import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:room_mates/src/modules/expenses/controller/expenses_controller.dart';

import '/src/src.dart';

class AddExpenseView extends ConsumerStatefulWidget {
  const AddExpenseView({super.key});

  @override
  ConsumerState<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends ConsumerState<AddExpenseView> {
  final formKey = GlobalKey<FormState>();
  TextEditingController datePickerController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController otherExpenseController = TextEditingController();
  TextEditingController rateExpenseController = TextEditingController();
  List<ExpenseType> expenseTypes = [
    ExpenseType.groceryItems,
    ExpenseType.vegtables,
    ExpenseType.others,
  ];

  ExpenseType selecredExpenseType = ExpenseType.vegtables;
  late String uid;
  late UserModel user;
  DateTime? selectedPurchaseDate;

  @override
  void initState() {
    super.initState();
    _init();
  }

  _init() {
    uid = ref.read(authControllerProvider.notifier).userId as String;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColorConstants.canvasColor,
          title: Text(
            "Add Expense",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              context.go('/');
            },
          ),
        ),
        body: Padding(
          padding: EdgeInsets.all(12),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Text(
                  "Expense Type",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      children: [
                        Radio(
                          value: ExpenseType.groceryItems,
                          groupValue: selecredExpenseType,
                          onChanged: (value) {
                            selecredExpenseType = value!;
                            setState(() {});
                          },
                        ),
                        5.width,

                        Text("Grosery"),
                      ],
                    ),
                    Row(
                      children: [
                        Radio(
                          value: ExpenseType.vegtables,
                          groupValue: selecredExpenseType,
                          onChanged: (value) {
                            selecredExpenseType = value!;
                            setState(() {});
                          },
                        ),
                        5.width,

                        Text("Vegtables"),
                      ],
                    ),
                    Row(
                      children: [
                        Radio(
                          value: ExpenseType.others,
                          groupValue: selecredExpenseType,
                          onChanged: (value) {
                            selecredExpenseType = value!;
                            setState(() {});
                          },
                        ),
                        5.width,
                        Text("Others"),
                      ],
                    ),
                  ],
                ),

                if (selecredExpenseType == ExpenseType.others)
                  AppTextField(
                    textFieldType: TextFieldType.OTHER,
                    controller: otherExpenseController,
                    decoration: InputDecoration(
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.receipt),
                      label: Text("Enter Expense Type"),
                    ),
                  ),

                AppTextField(
                  textFieldType: TextFieldType.OTHER,
                  controller: rateExpenseController,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*$')),
                  ],
                  decoration: InputDecoration(
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.currency_rupee),
                    label: Text("Enter Rate"),
                  ),
                ),

                AppTextField(
                  textFieldType: TextFieldType.OTHER,
                  readOnly: true,
                  controller: datePickerController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_month),
                    label: Text("Purchase Date"),
                  ),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2003),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      setState(() {
                        selectedPurchaseDate = pickedDate;
                        log(pickedDate);
                        datePickerController.text = DateFormat.yMMMEd().format(
                          pickedDate,
                        );
                      });
                    }
                  },
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "Purchase Date is Required";
                    }
                    return null;
                  },
                ),

                AppTextField(
                  textFieldType: TextFieldType.OTHER,
                  controller: descriptionController,
                  maxLines: 4,
                  minLines: 4,
                  decoration: InputDecoration(
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),

                    label: Text("Description"),
                  ),
                ),

                Center(
                  child: AppButton(
                    padding: EdgeInsets.all(3),
                    text: "Add",
                    textStyle: TextStyle(color: Colors.white),
                    color: AppColorConstants.canvasColor,
                    onTap: () async {
                      if (formKey.currentState!.validate()) {
                        ExpenseModel expense = ExpenseModel(
                          userId: uid,
                          expenseType: selecredExpenseType,
                          description: descriptionController.text.trim(),
                          others: otherExpenseController.text,
                          dateOfPurchase: selectedPurchaseDate!,
                          rate: double.parse(rateExpenseController.text),
                        );
                        log("expense : $expense");
                        bool res = await ref
                            .read(expenseControllerProvider.notifier)
                            .createExpense(expense);
                        await ref
                            .read(expenseControllerProvider.notifier)
                            .fetchAllExpensesWithUsers();
                        if (res && mounted) {
                          context.go('/');
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
