class Car {
  final String? id;
  final String brand;
  final String model;
  final int year;
  final double price;
  final String description;
  final String engine;
  final int horsepower;
  final String transmission;
  final String fuelType;
  final String? imageUrl;
  final DateTime? createdAt;

  Car({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    this.description = '',
    this.engine = '',
    this.horsepower = 0,
    this.transmission = 'Automatic',
    this.fuelType = 'Gasoline',
    this.imageUrl,
    this.createdAt,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'],
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] ?? 2024,
      price: (json['price'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      engine: json['engine'] ?? '',
      horsepower: json['horsepower'] ?? 0,
      transmission: json['transmission'] ?? 'Automatic',
      fuelType: json['fuel_type'] ?? 'Gasoline',
      imageUrl: json['image_url'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'description': description,
      'engine': engine,
      'horsepower': horsepower,
      'transmission': transmission,
      'fuel_type': fuelType,
      'image_url': imageUrl,
    };
  }

  String get fullName => '$year $brand $model';
}
