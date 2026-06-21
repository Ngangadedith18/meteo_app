class ForecastDay {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String description;
  final String icon;

  ForecastDay({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.icon,
  });
}

class ForecastModel {
  final List<ForecastDay> days;

  ForecastModel({required this.days});

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final List items = json['list'] as List;

    // L'API renvoie des données toutes les 3h
    // On groupe par jour et on garde min/max
    final Map<String, List<dynamic>> grouped = {};

    for (final item in items) {
      final dt = DateTime.fromMillisecondsSinceEpoch(
          (item['dt'] as int) * 1000);
      final key = '${dt.year}-${dt.month}-${dt.day}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final List<ForecastDay> days = grouped.entries.map((entry) {
      final dayItems = entry.value;
      final temps = dayItems
          .map((i) => (i['main']['temp'] as num).toDouble())
          .toList();
      final firstItem = dayItems[dayItems.length ~/ 2];

      return ForecastDay(
        date: DateTime.fromMillisecondsSinceEpoch(
            (firstItem['dt'] as int) * 1000),
        tempMin: temps.reduce((a, b) => a < b ? a : b),
        tempMax: temps.reduce((a, b) => a > b ? a : b),
        description: firstItem['weather'][0]['description'] as String,
        icon: firstItem['weather'][0]['icon'] as String,
      );
    }).toList();

    // On saute le jour actuel et on garde 5 jours
    return ForecastModel(
      days: days.skip(1).take(5).toList(),
    );
  }
}