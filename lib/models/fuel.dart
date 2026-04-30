class Fuel {
  int? id;
  String type;
  double price;
  DateTime date;

  Fuel({this.id, required this.type, required this.price, required this.date});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'price': price,
      'date': date.toIso8601String(),
    };
  }

  factory Fuel.fromMap(Map<String, dynamic> map) {
    return Fuel(
      id: map['id'],
      type: map['type'],
      price: (map['price'] as num).toDouble(),
      date: DateTime.parse(map['date']),
    );
  }
}