import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel product;

  const EditProductScreen({Key? key, required this.product}) : super(key: key);

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name, _description;
  late int _price, _stock;
  String? _imageUrl;
  bool _isLoading = false;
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
    _name = widget.product.name;
    _description = widget.product.description;
    _price = widget.product.price;
    _stock = widget.product.stock;
    _imageUrl = widget.product.imageUrl;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    try {
      await Provider.of<ProductProvider>(context, listen: false).updateProduct(
        widget.product.id,
        {
          'name': _name,
          'description': _description,
          'price': _price,
          'stock': _stock,
          'image_url': _imageUrl,
        },
        token,
        imageFile: _pickedImage,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil diperbarui')));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Produk'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  initialValue: _name,
                  decoration: const InputDecoration(labelText: 'Nama Produk'),
                  validator: (value) => value!.isEmpty ? 'Nama harus diisi' : null,
                  onSaved: (value) => _name = value!,
                ),
                TextFormField(
                  initialValue: _price > 0 ? _price.toString() : '',
                  decoration: const InputDecoration(labelText: 'Harga'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return 'Harga harus diisi';
                    if (int.tryParse(value) == null) return 'Harga harus berupa angka valid';
                    return null;
                  },
                  onSaved: (value) => _price = int.parse(value!),
                ),
                TextFormField(
                  initialValue: _stock > 0 ? _stock.toString() : '',
                  decoration: const InputDecoration(labelText: 'Stok'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return 'Stok harus diisi';
                    if (int.tryParse(value) == null) return 'Stok harus berupa angka valid';
                    return null;
                  },
                  onSaved: (value) => _stock = int.parse(value!),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      margin: const EdgeInsets.only(top: 8, right: 10),
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: Colors.grey),
                      ),
                      child: _pickedImage != null
                          ? Image.file(File(_pickedImage!.path), fit: BoxFit.cover)
                          : (_imageUrl != null && _imageUrl!.isNotEmpty
                              ? Image.network(_imageUrl!, fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, _) => const Icon(Icons.broken_image))
                              : const Center(child: Text('Belum ada gambar', textAlign: TextAlign.center))),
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
                            initialValue: _imageUrl,
                            decoration: const InputDecoration(labelText: 'Atau Masukkan URL Gambar (Opsional)'),
                            onSaved: (value) => _imageUrl = value,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  maxLines: 3,
                  validator: (value) => value!.isEmpty ? 'Deskripsi harus diisi' : null,
                  onSaved: (value) => _description = value!,
                ),
                const SizedBox(height: 32),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                        ),
                        child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
