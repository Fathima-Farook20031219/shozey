class Product {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final String description;
  final List<int> availableSizes;
  final List<String> availableColors;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.availableSizes,
    required this.availableColors,
  });

  factory Product.fromMap(Map<String, dynamic> map, String id) {
    return Product(
      id: map['id']?.toString() ?? id,
      name: map['name']?.toString() ?? '',
      price: (map['price'] is num)
          ? (map['price'] as num).toDouble()
          : double.tryParse(map['price']?.toString() ?? '0') ?? 0.0,
      imageUrl: map['imageUrl']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      availableSizes: (map['availableSizes'] as List<dynamic>?)
              ?.map((item) => int.tryParse(item.toString()) ?? 0)
              .where((size) => size > 0)
              .toList() ??
          [],
      availableColors: (map['availableColors'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'description': description,
      'availableSizes': availableSizes,
      'availableColors': availableColors,
    };
  }
}

// MEN PRODUCTS (8 products)
List<Product> getMenProducts() {
  return [
    Product(
      id: 'men_1',
      name: 'Nike Air Max 2024',
      price: 129.99,
      imageUrl: 'assets/images/product01_men.jpg',
      category: 'men',
      description: 'Premium running shoes with maximum comfort and style',
      availableSizes: [39, 40, 41, 42, 43, 44],
      availableColors: ['Black', 'White', 'Red', 'Blue'],
    ),
    Product(
      id: 'men_2',
      name: 'Adidas Ultraboost',
      price: 159.99,
      imageUrl: 'assets/images/product02_men.jpg',
      category: 'men',
      description: 'Ultimate energy return with responsive cushioning',
      availableSizes: [40, 41, 42, 43, 44],
      availableColors: ['Black', 'Blue', 'Gray', 'White'],
    ),
    Product(
      id: 'men_3',
      name: 'Puma RS-X',
      price: 109.99,
      imageUrl: 'assets/images/product03_men.jpg',
      category: 'men',
      description: 'Bold retro silhouette with modern comfort',
      availableSizes: [39, 40, 41, 42, 43],
      availableColors: ['White', 'Black', 'Red', 'Yellow'],
    ),
    Product(
      id: 'men_4',
      name: 'New Balance 990',
      price: 184.99,
      imageUrl: 'assets/images/product04_men.jpg',
      category: 'men',
      description: 'Classic heritage style with premium materials',
      availableSizes: [40, 41, 42, 43, 44, 45],
      availableColors: ['Gray', 'Navy', 'Black', 'White'],
    ),
    Product(
      id: 'men_5',
      name: 'Reebok Nano X3',
      price: 139.99,
      imageUrl: 'assets/images/product05_men.jpg',
      category: 'men',
      description: 'Training shoes for maximum performance',
      availableSizes: [40, 41, 42, 43, 44],
      availableColors: ['Black', 'White', 'Red', 'Blue'],
    ),
    Product(
      id: 'men_6',
      name: 'Under Armour Charged',
      price: 89.99,
      imageUrl: 'assets/images/product06_men.jpg',
      category: 'men',
      description: 'Lightweight and breathable running shoes',
      availableSizes: [39, 40, 41, 42, 43],
      availableColors: ['Black', 'Blue', 'Gray', 'Red'],
    ),
    Product(
      id: 'men_7',
      name: 'Asics Gel-Kayano',
      price: 159.99,
      imageUrl: 'assets/images/product07_men.jpg',
      category: 'men',
      description: 'Superior stability and comfort for long runs',
      availableSizes: [40, 41, 42, 43, 44, 45],
      availableColors: ['Black', 'White', 'Blue', 'Gray'],
    ),
    Product(
      id: 'men_8',
      name: 'Converse Chuck Taylor',
      price: 69.99,
      imageUrl: 'assets/images/product08_men.jpg',
      category: 'men',
      description: 'Iconic canvas sneaker for everyday wear',
      availableSizes: [39, 40, 41, 42, 43, 44],
      availableColors: ['Black', 'White', 'Red', 'Navy'],
    ),
  ];
}

// WOMEN PRODUCTS (10 products)
List<Product> getWomenProducts() {
  return [
    Product(
      id: 'women_1',
      name: 'Nike Air Force 1',
      price: 119.99,
      imageUrl: 'assets/images/product01_women.jpg',
      category: 'women',
      description: 'Classic white sneaker with timeless style',
      availableSizes: [36, 37, 38, 39, 40, 41],
      availableColors: ['White', 'Black', 'Pink', 'Beige'],
    ),
    Product(
      id: 'women_2',
      name: 'Adidas Stan Smith',
      price: 89.99,
      imageUrl: 'assets/images/product02_women.jpg',
      category: 'women',
      description: 'Clean and minimalist tennis-inspired sneaker',
      availableSizes: [36, 37, 38, 39, 40],
      availableColors: ['White', 'Green', 'Black', 'Pink'],
    ),
    Product(
      id: 'women_3',
      name: 'Puma Cali Sport',
      price: 79.99,
      imageUrl: 'assets/images/product03_women.jpg',
      category: 'women',
      description: 'Chunky retro sneaker with feminine touch',
      availableSizes: [36, 37, 38, 39, 40, 41],
      availableColors: ['White', 'Pink', 'Black', 'Beige'],
    ),
    Product(
      id: 'women_4',
      name: 'New Balance 327',
      price: 99.99,
      imageUrl: 'assets/images/product04_women.jpg',
      category: 'women',
      description: 'Vintage-inspired runner with modern updates',
      availableSizes: [36, 37, 38, 39, 40],
      availableColors: ['Navy', 'Gray', 'Beige', 'White'],
    ),
    Product(
      id: 'women_5',
      name: 'Reebok Club C',
      price: 84.99,
      imageUrl: 'assets/images/product05_women.jpg',
      category: 'women',
      description: 'Classic tennis shoe with soft leather upper',
      availableSizes: [36, 37, 38, 39, 40, 41],
      availableColors: ['White', 'Chalk', 'Green', 'Pink'],
    ),
    Product(
      id: 'women_6',
      name: 'Vans Old Skool',
      price: 69.99,
      imageUrl: 'assets/images/product06_women.jpg',
      category: 'women',
      description: 'Skateboarding classic with side stripe',
      availableSizes: [36, 37, 38, 39, 40],
      availableColors: ['Black', 'White', 'Pink', 'Blue'],
    ),
    Product(
      id: 'women_7',
      name: 'Converse Run Star',
      price: 89.99,
      imageUrl: 'assets/images/product07_women.jpg',
      category: 'women',
      description: 'Elevated platform sneaker with comfort',
      availableSizes: [36, 37, 38, 39, 40, 41],
      availableColors: ['Black', 'White', 'Red', 'Pink'],
    ),
    Product(
      id: 'women_8',
      name: 'Nike Dunk Low',
      price: 114.99,
      imageUrl: 'assets/images/product08_women.jpg',
      category: 'women',
      description: 'Colorful and comfortable everyday sneaker',
      availableSizes: [36, 37, 38, 39, 40],
      availableColors: ['White', 'Pink', 'Purple', 'Blue'],
    ),
    Product(
      id: 'women_9',
      name: 'Adidas Superstar',
      price: 94.99,
      imageUrl: 'assets/images/product09_women.jpg',
      category: 'women',
      description: 'Iconic shell toe sneaker with street cred',
      availableSizes: [36, 37, 38, 39, 40, 41],
      availableColors: ['White', 'Black', 'Gold', 'Pink'],
    ),
    Product(
      id: 'women_10',
      name: 'Puma Suede Classic',
      price: 74.99,
      imageUrl: 'assets/images/product10_women.jpg',
      category: 'women',
      description: 'Timeless suede sneaker for casual style',
      availableSizes: [36, 37, 38, 39, 40],
      availableColors: ['Black', 'Navy', 'Maroon', 'Pink'],
    ),
  ];
}

// KIDS PRODUCTS (7 products)
List<Product> getKidsProducts() {
  return [
    Product(
      id: 'kids_1',
      name: 'Nike Kids Air Max',
      price: 79.99,
      imageUrl: 'assets/images/product01_kid.jpg',
      category: 'kids',
      description: 'Comfortable and durable for active kids',
      availableSizes: [31, 32, 33, 34, 35, 36],
      availableColors: ['Blue', 'Red', 'Black', 'White'],
    ),
    Product(
      id: 'kids_2',
      name: 'Adidas Kids Run',
      price: 59.99,
      imageUrl: 'assets/images/product02_kid.jpg',
      category: 'kids',
      description: 'Lightweight running shoes for everyday play',
      availableSizes: [31, 32, 33, 34, 35],
      availableColors: ['Pink', 'Blue', 'White', 'Red'],
    ),
    Product(
      id: 'kids_3',
      name: 'Puma Kids Sneaker',
      price: 54.99,
      imageUrl: 'assets/images/product03_kid.jpg',
      category: 'kids',
      description: 'Stylish and comfortable for school',
      availableSizes: [32, 33, 34, 35, 36],
      availableColors: ['Black', 'Red', 'White', 'Blue'],
    ),
    Product(
      id: 'kids_4',
      name: 'New Balance Kids',
      price: 64.99,
      imageUrl: 'assets/images/product04_kid.jpg',
      category: 'kids',
      description: 'Supportive fit for growing feet',
      availableSizes: [31, 32, 33, 34, 35, 36],
      availableColors: ['Gray', 'Blue', 'Pink', 'White'],
    ),
    Product(
      id: 'kids_5',
      name: 'Reebok Kids Classic',
      price: 49.99,
      imageUrl: 'assets/images/product05_kid.jpg',
      category: 'kids',
      description: 'Durable design for active children',
      availableSizes: [31, 32, 33, 34, 35],
      availableColors: ['White', 'Black', 'Purple', 'Pink'],
    ),
    Product(
      id: 'kids_6',
      name: 'Vans Kids Old Skool',
      price: 54.99,
      imageUrl: 'assets/images/product06_kid.jpg',
      category: 'kids',
      description: 'Classic skate style for kids',
      availableSizes: [32, 33, 34, 35, 36],
      availableColors: ['Black', 'Blue', 'Red', 'White'],
    ),
    Product(
      id: 'kids_7',
      name: 'Converse Kids Chuck',
      price: 44.99,
      imageUrl: 'assets/images/product07_kid.jpg',
      category: 'kids',
      description: 'Iconic canvas sneaker for kids',
      availableSizes: [31, 32, 33, 34, 35, 36],
      availableColors: ['Black', 'Red', 'Yellow', 'Pink'],
    ),
  ];
}
