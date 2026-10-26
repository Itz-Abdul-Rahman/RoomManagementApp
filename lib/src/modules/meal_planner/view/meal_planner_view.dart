import 'package:intl/intl.dart';
import '/src/src.dart';

class MealPlannerView extends ConsumerStatefulWidget {
  const MealPlannerView({super.key});

  @override
  ConsumerState<MealPlannerView> createState() => _MealPlannerViewState();
}

class _MealPlannerViewState extends ConsumerState<MealPlannerView> {
  DateTime _weekStart = DateTime.now();
  bool isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  _init() {
    isLoaded = true;
    _weekStart = _mondayOf(DateTime.now());
    ref.read(mealPlanControllerProvider.notifier).watchWeek(_weekStart);
    if (mounted) {
      isLoaded = false;
      setState(() {});
    }
  }

  DateTime _mondayOf(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
  ).subtract(Duration(days: date.weekday - 1));

  void _changeWeek(int offset) {
    setState(() => _weekStart = _weekStart.add(Duration(days: 7 * offset)));
    ref.read(mealPlanControllerProvider.notifier).watchWeek(_weekStart);
  }

  Future<void> _editMeal(String day, String meal, String existingValue) async {
    final textController = TextEditingController(text: existingValue);
    final saved = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('${_label(day)} - ${_label(meal)}'),
            content: TextField(
              controller: textController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Example: Sambar, rice and vegetables',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    if (saved == true) {
      await ref
          .read(mealPlanControllerProvider.notifier)
          .updateMeal(
            weekStart: _weekStart,
            day: day,
            meal: meal,
            value: textController.text,
          );
    }
    textController.dispose();
  }

  String _label(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';

  @override
  Widget build(BuildContext context) {
    if (ref.watch(userProviderController)?.isAdmin != true) {
      return const Scaffold(
        body: Center(child: Text('Meal Planner is available to admins only.')),
      );
    }
    final plan =
        ref.watch(mealPlanControllerProvider) ??
        MealPlanModel.empty(_weekStart, '');
    final weekEnd = _weekStart.add(const Duration(days: 6));
    return Scaffold(
      body:
          !isLoaded
              ? Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _changeWeek(-1),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            '${DateFormat('d MMM').format(_weekStart)} - ${DateFormat('d MMM y').format(weekEnd)}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _changeWeek(1),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: MealPlanModel.dayKeys.length,
                      itemBuilder: (context, index) {
                        final day = MealPlanModel.dayKeys[index];
                        final date = _weekStart.add(Duration(days: index));
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_label(day)} • ${DateFormat('d MMM').format(date)}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                for (final meal in MealPlanModel.mealKeys)
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(_mealIcon(meal)),
                                    title: Text(_label(meal)),
                                    subtitle: Text(
                                      plan.mealFor(day, meal).isEmpty
                                          ? 'Tap to add meal'
                                          : plan.mealFor(day, meal),
                                    ),
                                    trailing: const Icon(Icons.edit_outlined),
                                    onTap:
                                        () => _editMeal(
                                          day,
                                          meal,
                                          plan.mealFor(day, meal),
                                        ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )
              : const AppShimmerCircle(),
    );
  }

  IconData _mealIcon(String meal) => switch (meal) {
    'breakfast' => Icons.breakfast_dining_outlined,
    'lunch' => Icons.lunch_dining_outlined,
    _ => Icons.dinner_dining_outlined,
  };
}
