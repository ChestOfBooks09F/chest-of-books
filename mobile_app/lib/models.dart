class Book {
  const Book(
      {required this.id,
      required this.title,
      required this.author,
      required this.category,
      required this.description,
      required this.coverUrl,
      required this.price,
      required this.stock,
      required this.releaseDate,
      required this.rating,
      required this.popularity,
      required this.featured,
      this.publisher = '',
      this.isbn = '',
      this.reviewCount = 0});
  final String id,
      title,
      author,
      category,
      description,
      coverUrl,
      releaseDate,
      publisher,
      isbn;
  final int price, stock, reviewCount, popularity;
  final double rating;
  final bool featured;
  factory Book.fromJson(Map<String, dynamic> json) => Book(
      id: '${json['_id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      author: '${json['author'] ?? ''}',
      category: '${json['category'] ?? ''}',
      publisher: '${json['publisher'] ?? ''}',
      isbn: '${json['isbn'] ?? ''}',
      description: '${json['description'] ?? ''}',
      coverUrl: '${json['coverUrl'] ?? ''}',
      price: (json['price'] as num?)?.round() ?? 0,
      stock: (json['stock'] as num?)?.round() ?? 0,
      releaseDate: '${json['releaseDate'] ?? ''}',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      popularity: (json['popularity'] as num?)?.round() ?? 0,
      featured: json['featured'] == true,
      reviewCount: (json['reviewCount'] as num?)?.round() ?? 0);
}

class CartLine {
  const CartLine(
      {required this.itemId,
      required this.book,
      required this.quantity,
      required this.lineTotal});
  final String itemId;
  final Book book;
  final int quantity, lineTotal;
}

class Address {
  const Address(
      {required this.id,
      required this.recipient,
      required this.phone,
      required this.line1,
      required this.line2,
      required this.city,
      required this.region,
      required this.postalCode,
      required this.country,
      required this.isDefault});
  final String id,
      recipient,
      phone,
      line1,
      line2,
      city,
      region,
      postalCode,
      country;
  final bool isDefault;
  factory Address.fromJson(Map<String, dynamic> json) => Address(
      id: '${json['_id'] ?? ''}',
      recipient: '${json['recipient'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      line1: '${json['line1'] ?? ''}',
      line2: '${json['line2'] ?? ''}',
      city: '${json['city'] ?? ''}',
      region: '${json['region'] ?? ''}',
      postalCode: '${json['postalCode'] ?? ''}',
      country: '${json['country'] ?? 'Pakistan'}',
      isDefault: json['isDefault'] == true);
  Map<String, dynamic> toJson() => {
        'recipient': recipient,
        'phone': phone,
        'line1': line1,
        'line2': line2,
        'city': city,
        'region': region,
        'postalCode': postalCode,
        'country': country,
        'isDefault': isDefault
      };
  String get formatted => [
        line1,
        if (line2.isNotEmpty) line2,
        city,
        postalCode,
        country
      ].join(', ');
}

class Review {
  const Review(
      {required this.id,
      required this.userName,
      required this.rating,
      required this.body,
      required this.likes,
      required this.liked,
      required this.createdAt});
  final String id, userName, body, createdAt;
  final int rating, likes;
  final bool liked;
  factory Review.fromJson(Map<String, dynamic> json, String? userId) {
    final likes = (json['likes'] as List? ?? []).map((id) => '$id').toList();
    return Review(
        id: '${json['_id']}',
        userName: '${json['userName'] ?? 'Reader'}',
        rating: (json['rating'] as num?)?.round() ?? 0,
        body: '${json['body'] ?? ''}',
        likes: likes.length,
        liked: userId != null && likes.contains(userId),
        createdAt: '${json['createdAt'] ?? ''}');
  }
}

class StoreOrder {
  const StoreOrder(
      {required this.id,
      required this.orderNumber,
      required this.status,
      required this.total,
      required this.createdAt,
      required this.items,
      required this.address,
      required this.statusHistory});
  final String id, orderNumber, status, createdAt;
  final int total;
  final List<Map<String, dynamic>> items, statusHistory;
  final Address address;
  factory StoreOrder.fromJson(Map<String, dynamic> json) => StoreOrder(
      id: '${json['_id']}',
      orderNumber: '${json['orderNumber']}',
      status: '${json['status']}',
      total: (json['total'] as num?)?.round() ?? 0,
      createdAt: '${json['createdAt'] ?? ''}',
      items: (json['items'] as List? ?? []).cast<Map<String, dynamic>>(),
      address: Address.fromJson(
          (json['address'] as Map?)?.cast<String, dynamic>() ?? {}),
      statusHistory:
          (json['statusHistory'] as List? ?? []).cast<Map<String, dynamic>>());
}
