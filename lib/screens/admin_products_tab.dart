// lib/screens/admin/admin_products_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/admin_provider.dart';
import '../../models/product_model.dart';
import 'admin_product_form.dart';

class AdminProductsTab extends StatelessWidget {
  const AdminProductsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final products = provider.products;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(children: [
            Expanded(
              child: Text('Товары (${products.length})',
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1E21))),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AdminProductForm()),
              ).then((_) => provider.loadProducts()),
              icon: const Icon(Icons.add_rounded,
                  size: 18, color: Colors.white),
              label: Text('Добавить',
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E8C),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ]),
        ),

        Expanded(
          child: provider.isProductsLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFFE91E8C)))
              : products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📦', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text('Товаров пока нет',
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF9CA3AF))),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFFE91E8C),
                      onRefresh: provider.loadProducts,
                      child: ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 80),
                        itemCount: products.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, i) => _ProductRow(
                          product: products[i],
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminProductForm(
                                  product: products[i]),
                            ),
                          ).then((_) => provider.loadProducts()),
                          onDelete: () => _confirmDelete(
                              context, provider, products[i]),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, AdminProvider provider,
      ProductModel product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Удалить товар?',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
        content: Text(
            '«${product.name}» будет удалён навсегда.',
            style: GoogleFonts.inter(
                fontSize: 14, color: const Color(0xFF6B7280))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Отмена',
                  style: GoogleFonts.inter(
                      color: const Color(0xFF6B7280)))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Удалить',
                  style: GoogleFonts.inter(
                      color: const Color(0xFFEA4335),
                      fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (ok == true && product.id != null) {
      await provider.deleteProduct(product.id!);
    }
  }
}

class _ProductRow extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ProductRow(
      {required this.product,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(children: [
        // Фото
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 64,
            height: 64,
            child: product.imageUrl.isNotEmpty
                ? Image.network(product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _ph())
                : _ph(),
          ),
        ),
        const SizedBox(width: 12),

        // Инфо
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name,
                  style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1C1E21)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(product.priceLabel,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFE91E8C))),
              const SizedBox(height: 4),
              Row(children: [
                _Badge(label: product.categoryLabel,
                    color: const Color(0xFFE91E8C)),
                const SizedBox(width: 6),
                _Badge(
                  label: product.stock > 0
                      ? '${product.stock} шт.'
                      : 'Нет в наличии',
                  color: product.stock > 0
                      ? const Color(0xFF34A853)
                      : const Color(0xFFEA4335),
                ),
              ]),
            ],
          ),
        ),

        // Кнопки
        Column(children: [
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined,
                color: Color(0xFF1A73E8), size: 20),
            tooltip: 'Редактировать',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(height: 8),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded,
                color: Color(0xFFEA4335), size: 20),
            tooltip: 'Удалить',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ]),
      ]),
    );
  }

  Widget _ph() => Container(
        color: const Color(0xFFFFF0F7),
        child: const Icon(Icons.spa_rounded,
            color: Color(0xFFE91E8C), size: 28),
      );
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6)),
        child: Text(label,
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color)),
      );
}
