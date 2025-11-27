import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/products_provider.dart';
import '../providers/auth_provider.dart';
import 'add_edit_product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _searchQuery = '';
  String? _selectedCategoryId;
  bool _showLowStockOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Produk'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.isAdmin || authProvider.isSupervisor) {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _navigateToAddProduct(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<ProductsProvider>(
        builder: (context, productsProvider, child) {
          if (productsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          var filteredProducts = productsProvider.activeProducts;

          // Apply search filter
          if (_searchQuery.isNotEmpty) {
            filteredProducts = filteredProducts.where((product) {
              return product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                     product.barcode.contains(_searchQuery);
            }).toList();
          }

          // Apply category filter
          if (_selectedCategoryId != null) {
            filteredProducts = filteredProducts.where((product) =>
              product.categoryId == _selectedCategoryId).toList();
          }

          // Apply low stock filter
          if (_showLowStockOnly) {
            filteredProducts = filteredProducts.where((product) =>
              product.isLowStock).toList();
          }

          return Column(
            children: [
              // Search and filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Search bar
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Cari produk...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    // Filters row
                    Row(
                      children: [
                        // Category filter
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            value: _selectedCategoryId,
                            decoration: const InputDecoration(
                              hintText: 'Semua Kategori',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('Semua Kategori'),
                              ),
                              ...productsProvider.categories.map((category) {
                                return DropdownMenuItem(
                                  value: category.id,
                                  child: Text(category.name),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoryId = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Low stock filter
                        FilterChip(
                          label: const Text('Stok Menipis'),
                          selected: _showLowStockOnly,
                          onSelected: (selected) {
                            setState(() {
                              _showLowStockOnly = selected;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Products list
              Expanded(
                child: filteredProducts.isEmpty
                  ? const Center(
                      child: Text('Tidak ada produk ditemukan'),
                    )
                  : ListView.builder(
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        final category = productsProvider.getCategoryById(product.categoryId);

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: ListTile(
                            leading: product.imageUrl != null
                              ? CircleAvatar(
                                  backgroundImage: NetworkImage(product.imageUrl!),
                                )
                              : CircleAvatar(
                                  child: Text(product.name[0].toUpperCase()),
                                ),
                            title: Text(product.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Barcode: ${product.barcode}'),
                                Text('Kategori: ${category?.name ?? 'Unknown'}'),
                                Text('Stok: ${product.stock} ${product.isLowStock ? '(Menipis!)' : ''}',
                                    style: TextStyle(
                                      color: product.isLowStock ? Colors.red : Colors.green,
                                      fontWeight: product.isLowStock ? FontWeight.bold : FontWeight.normal,
                                    )),
                                Text('Harga: Rp ${product.sellingPrice.toStringAsFixed(0)}'),
                              ],
                            ),
                            trailing: Consumer<AuthProvider>(
                              builder: (context, authProvider, child) {
                                if (authProvider.isAdmin || authProvider.isSupervisor) {
                                  return PopupMenuButton<String>(
                                    onSelected: (value) => _handleProductAction(product, value),
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus'),
                                      ),
                                    ],
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                            onTap: () => _showProductDetails(product),
                          ),
                        );
                      },
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditProductScreen(),
      ),
    );
  }

  void _handleProductAction(Product product, String action) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddEditProductScreen(product: product),
          ),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(product);
        break;
    }
  }

  void _showDeleteConfirmation(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Apakah Anda yakin ingin menghapus produk "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
              final success = await productsProvider.deleteProduct(product.id);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Produk berhasil dihapus')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showProductDetails(Product product) {
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
    final category = productsProvider.getCategoryById(product.categoryId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (product.imageUrl != null) ...[
                Center(
                  child: Image.network(
                    product.imageUrl!,
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text('Barcode: ${product.barcode}'),
              Text('Kategori: ${category?.name ?? 'Unknown'}'),
              Text('Stok: ${product.stock}'),
              Text('Harga Jual: Rp ${product.sellingPrice.toStringAsFixed(0)}'),
              Text('Harga Modal: Rp ${product.costPrice.toStringAsFixed(0)}'),
              Text('Laba: Rp ${product.profitMargin.toStringAsFixed(0)} (${product.profitPercentage.toStringAsFixed(1)}%)'),
              if (product.description != null) ...[
                const SizedBox(height: 8),
                Text('Deskripsi: ${product.description}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}