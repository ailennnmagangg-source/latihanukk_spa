class Product {
  final String? id;
  final String name;
  final String category;
  final double price;
  final int stok; // Gunakan 'stok' sesuai nama kolom di Supabase
  final String imageUrl;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stok, // Wajib ada di sini
    required this.imageUrl,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['produkid']?.toString(),
      name: map['namaproduk'] ?? '', // Sesuai kolom namaproduk
      category: map['kategori'] ?? '', // Sesuai kolom kategori
      price: (map['harga'] ?? 0).toDouble(), // Sesuai kolom harga
      stok: map['stok'] ?? 0, // Sesuai kolom stok
      imageUrl: map['gambarurl'] ?? '', // Sesuai kolom gambarurl
    );
  }
}