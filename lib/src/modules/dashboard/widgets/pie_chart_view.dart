import 'package:fl_chart/fl_chart.dart';
import 'package:lottie/lottie.dart';
import '/src/src.dart';

class ExpensePieChart extends StatelessWidget {
  final List<UserExpenseSummary> summary;

  const ExpensePieChart({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    double total = summary.fold(
      0,
      (double sum, item) => sum + item.totalAmount,
    );

    return SizedBox(
      height: 250,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 45,
          sections:
              summary.map((item) {
                final percentage = (item.totalAmount / total) * 100;

                return PieChartSectionData(
                  value: item.totalAmount,
                  title: "${percentage.toStringAsFixed(1)}%",
                  color: getRandomColor(item.userId.hashCode),
                  radius: 70,
                  titleStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.white,
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Color getRandomColor(int seed) {
    final random = seed % 255;
    return Color.fromARGB(255, random, 100 + (seed % 150), 180 - (seed % 100));
  }
}

class ExpenseBarChart extends StatelessWidget {
  final List<UserExpenseSummary> summary;

  const ExpenseBarChart({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  int index = value.toInt();
                  if (index >= summary.length) return const Text("");
                  return Text(
                    summary[index].userName,
                    style: const TextStyle(fontSize: 12),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          ),
          barGroups:
              summary.asMap().entries.map((entry) {
                int index = entry.key;
                var item = entry.value;

                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: item.totalAmount,
                      color: getRandomColor(item.userId.hashCode),
                      width: 22,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }

  Color getRandomColor(int seed) {
    final random = seed % 255;
    return Color.fromARGB(255, random, 150 - (seed % 100), 200 - (seed % 50));
  }
}

class ExpensePieChartFancy extends StatefulWidget {
  final List<UserExpenseSummary> summary;

  const ExpensePieChartFancy({super.key, required this.summary});

  @override
  State<StatefulWidget> createState() => _ExpensePieChartFancyState();
}

class _ExpensePieChartFancyState extends State<ExpensePieChartFancy> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.summary.isNotEmpty) ...[
          AspectRatio(
            aspectRatio: 1.3,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        touchedIndex = -1;
                        return;
                      }
                      touchedIndex =
                          response.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                sectionsSpace: 0,
                centerSpaceRadius: 0,
                sections: _buildSections(),
              ),
            ),
          ),
          Divider(color: Colors.grey),
          ...widget.summary.asMap().entries.map((e) {
            int index = e.key;
            return Row(
              spacing: 5,
              children: [
                Container(
                  height: 10,
                  width: 10,
                  decoration: BoxDecoration(
                    color: _getColor(index),
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                5.height,
                Text("${e.value.userName} - ${e.value.totalAmount}"),
              ],
            );
          }),
        ] else
          Lottie.asset('assets/animation_gif/nodata.json', height: 300),
      ],
    );
  }

  List<PieChartSectionData> _buildSections() {
    double totalAmount = widget.summary.fold(
      0,
      (double sum, item) => sum + item.totalAmount,
    );

    return List.generate(widget.summary.length, (i) {
      final item = widget.summary[i];
      final isTouched = i == touchedIndex;

      final fontSize = isTouched ? 22.0 : 16.0;
      final radius = isTouched ? 115.0 : 100.0;
      final badgeSize = isTouched ? 55.0 : 40.0;

      final percentage =
          totalAmount == 0 ? 0 : (item.totalAmount / totalAmount) * 100;

      return PieChartSectionData(
        value: item.totalAmount,
        color: _getColor(i),
        radius: radius,
        title: "${percentage.toStringAsFixed(1)}%",
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
        badgeWidget: Tooltip(
          message: "${item.userName}- ${item.totalAmount}",
          child: _BadgeWidget(
            userName: item.userName,
            avatarUrl: item.avatarUrl,
            size: badgeSize,
            borderColor: _getColor(i),
          ),
        ),
        badgePositionPercentageOffset: .98,
      );
    });
  }
}

Color _getColor(int index) {
  final colors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.cyan,
    Colors.amber,
    Colors.indigo,
  ];
  return colors[index % colors.length];
}

class _BadgeWidget extends StatelessWidget {
  final String userName;
  final String? avatarUrl;
  final double size;
  final Color borderColor;

  const _BadgeWidget({
    required this.userName,
    required this.avatarUrl,
    required this.size,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: PieChart.defaultDuration,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            offset: const Offset(3, 3),
            blurRadius: 3,
          ),
        ],
      ),
      padding: EdgeInsets.all(size * .15),
      child: ClipOval(
        child:
            avatarUrl != null && avatarUrl!.isNotEmpty
                ? Image.network(avatarUrl!, fit: BoxFit.cover)
                : Center(
                  child: Text(
                    userName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: size * 0.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
      ),
    );
  }
}
