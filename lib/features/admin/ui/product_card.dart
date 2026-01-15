import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latihanukk_spa/features/product/data/product_model.dart'; // Jalankan 'flutter pub add intl'

class ProductCard extends StatelessWidget {
  final Product item;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.item,
    this.isAdmin = true,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Format mata uang untuk menghilangkan .00
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp. ',
      decimalDigits: 0,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Produk
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Image.network(
                item.imageUrl,
                width: double.infinity,
                height: 120, // Tentukan tinggi gambar
                fit: BoxFit.cover,
              )
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  currencyFormatter.format(item.price),
                  style: const TextStyle(
                    color: Color(0xFF3D7E91), // Warna Teal sesuai gambar
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.category,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                                      Text(
                      "Stok ${item.stok}",
                      style: TextStyle(
                        // LOGIKA WARNA STOK:
                        // Jika stok di bawah 10 warna Merah, jika tidak warna Abu-abu
                        color: item.stok < 10 ? Colors.red : Colors.grey[600], 
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),

                    if (isAdmin)
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onEdit,
                          child: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF3D7E91)),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: onDelete,
                          child: const Icon(Icons.delete_outline, size: 20, color: Color(0xFF3D7E91)),
                        ),
                      ],
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}