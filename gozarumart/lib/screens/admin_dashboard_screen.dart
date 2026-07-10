import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import 'edit_product_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _addFormKey = GlobalKey<FormState>();
  String _name = '';
  String _description = '';
  int _price = 0;
  int _stock = 0;
  String? _imageUrl;
  bool _isAdding = false;
  XFile? _pickedImage;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = pickedFile;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ProductProvider>(context, listen: false).fetchProducts());
  }

  Future<void> _addProduct() async {
    if (!_addFormKey.currentState!.validate()) return;
    _addFormKey.currentState!.save();

    setState(() {
      _isAdding = true;
    });

    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    final newProduct = ProductModel(
      id: 0,
      name: _name,
      description: _description,
      price: _price,
      stock: _stock,
      imageUrl: _imageUrl,
    );

    try {
      await Provider.of<ProductProvider>(context, listen: false)
          .addProduct(newProduct, token, imageFile: _pickedImage);
      _addFormKey.currentState!.reset();
      setState(() {
        _pickedImage = null; // reset image
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil ditambahkan')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() {
        _isAdding = false;
      });
    }
  }

  Future<void> _updateStock(int id, int currentStock) async {
    int newStock = currentStock;
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Stok'),
        content: TextFormField(
          initialValue: currentStock.toString(),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Stok Baru'),
          onChanged: (val) {
            newStock = int.tryParse(val) ?? currentStock;
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Simpan')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Provider.of<ProductProvider>(context, listen: false).updateStock(id, newStock, token);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stok berhasil diupdate')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productData = Provider.of<ProductProvider>(context);
    final products = productData.products;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Form Tambah Produk
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _addFormKey,
              child: ExpansionTile(
                title: const Text('Tambah Produk Baru', style: TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Nama Produk'),
                    validator: (val) => val!.isEmpty ? 'Harus diisi' : null,
                    onSaved: (val) => _name = val!,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(labelText: 'Harga'),
                          keyboardType: TextInputType.number,
                          validator: (val) => val!.isEmpty ? 'Harus diisi' : null,
                          onSaved: (val) => _price = int.parse(val!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(labelText: 'Stok'),
                          keyboardType: TextInputType.number,
                          validator: (val) => val!.isEmpty ? 'Harus diisi' : null,
                          onSaved: (val) => _stock = int.parse(val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        margin: const EdgeInsets.only(top: 8, right: 10),
                        decoration: BoxDecoration(
                          border: Border.all(width: 1, color: Colors.grey),
                        ),
                        child: _pickedImage != null
                            ? Image.file(File(_pickedImage!.path), fit: BoxFit.cover)
                            : (_imageUrl != null && _imageUrl!.isNotEmpty
                                ? Image.network(_imageUrl!, fit: BoxFit.cover,
                                    errorBuilder: (ctx, err, _) => const Icon(Icons.broken_image))
                                : const Center(child: Text('Kosong', textAlign: TextAlign.center, style: TextStyle(fontSize: 10)))),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.image),
                              label: const Text('Pilih Gambar dari Laptop/HP'),
                              onPressed: _pickImage,
                            ),
                            TextFormField(
                              decoration: const InputDecoration(labelText: 'Atau Masukkan URL Gambar'),
                              onSaved: (val) => _imageUrl = val,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                    validator: (val) => val!.isEmpty ? 'Harus diisi' : null,
                    onSaved: (val) => _description = val!,
                  ),
                  const SizedBox(height: 16),
                  _isAdding
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _addProduct,
                          child: const Text('Simpan Produk'),
                        ),
                ],
              ),
            ),
          ),
          const Divider(),
          // List Produk
          Expanded(
            child: productData.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (ctx, i) => ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(products[i].imageUrl ?? 'https://via.placeholder.com/150'),
                      ),
                      title: Text(products[i].name),
                      subtitle: Text('Stok: ${products[i].stock} | Rp ${products[i].price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EditProductScreen(product: products[i]),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.inventory, color: Theme.of(context).colorScheme.secondary),
                            onPressed: () => _updateStock(products[i].id, products[i].stock),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
