import 'dart:convert';

enum Recurrence { none, yearly, monthly, weekly }

class CountdownItem {
  final String id;
  final String title;
  final String remarks;
  final DateTime date;
  final int colorIndex;
  final bool isAllDay;
  final bool showRing;
  final int ringDurationDays;
  final String category;
  final Recurrence recurrence;
  final int sortOrder;
  final int? customColorValue;

  CountdownItem({
    required this.id,
    required this.title,
    this.remarks = '',
    required this.date,
    required this.colorIndex,
    this.isAllDay = true,
    this.showRing = false,
    this.ringDurationDays = 7,
    this.category = '',
    this.recurrence = Recurrence.none,
    required this.sortOrder,
    this.customColorValue,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'remarks': remarks,
      'date': date.toIso8601String(),
      'colorIndex': colorIndex,
      'isAllDay': isAllDay,
      'showRing': showRing,
      'ringDurationDays': ringDurationDays,
      'category': category,
      'recurrence': recurrence.name,
      'sortOrder': sortOrder,
      'customColorValue': customColorValue,
    };
  }

  factory CountdownItem.fromMap(Map<String, dynamic> map) {
    return CountdownItem(
      id: map['id'],
      title: map['title'],
      remarks: map['remarks'] ?? '',
      date: DateTime.parse(map['date']),
      colorIndex: map['colorIndex'],
      isAllDay: map['isAllDay'] ?? true,
      showRing: map['showRing'] ?? false,
      ringDurationDays: map['ringDurationDays'] ?? 7,
      category: map['category'] ?? '',
      recurrence: Recurrence.values.firstWhere(
          (e) => e.name == map['recurrence'],
          orElse: () => Recurrence.none),
      sortOrder: map['sortOrder'] ?? 0,
      customColorValue: map['customColorValue'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CountdownItem.fromJson(String source) =>
      CountdownItem.fromMap(json.decode(source));

  CountdownItem copyWith({
    String? id,
    String? title,
    String? remarks,
    DateTime? date,
    int? colorIndex,
    bool? isAllDay,
    bool? showRing,
    int? ringDurationDays,
    String? category,
    Recurrence? recurrence,
    int? sortOrder,
    int? customColorValue,
  }) {
    return CountdownItem(
      id: id ?? this.id,
      title: title ?? this.title,
      remarks: remarks ?? this.remarks,
      date: date ?? this.date,
      colorIndex: colorIndex ?? this.colorIndex,
      isAllDay: isAllDay ?? this.isAllDay,
      showRing: showRing ?? this.showRing,
      ringDurationDays: ringDurationDays ?? this.ringDurationDays,
      category: category ?? this.category,
      recurrence: recurrence ?? this.recurrence,
      sortOrder: sortOrder ?? this.sortOrder,
      customColorValue: customColorValue ?? this.customColorValue,
    );
  }
}
