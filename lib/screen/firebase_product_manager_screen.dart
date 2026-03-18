import 'package:flutter/material.dart';
import '../data/firebase_helper.dart';
import '../widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class FirebaseProductManagerScreen extends StatefulWidget {
  const FirebaseProductManagerScreen({super.key});

  @override
  State<FirebaseProductManagerScreen> createState() =>
      _FirebaseProductManagerScreenState();
}

class _FirebaseProductManagerScreenState
    extends State<FirebaseProductManagerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final _descriptionController = TextEditingController();
  final currencyFormat = NumberFormat('###,###,###', 'vi_VN');

  String? _editingId;
  String? _selectedCategoryId;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final productsData = await FirebaseHelper().getProducts();
      final categoriesData = await FirebaseHelper().getCategories();
      setState(() {
        _products = productsData;
        _categories = categoriesData;
      });
    } catch (e) {
      _showSnackBar('Lỗi tải dữ liệu: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      try {
        final productData = {
          'name': _nameController.text,
          'price': double.parse(_priceController.text),
          'image': _imageController.text,
          'description': _descriptionController.text,
          'categoryId': _selectedCategoryId,
        };

        if (_editingId == null) {
          await FirebaseHelper().insertProduct(productData);
          _showSnackBar('Đã thêm sản phẩm lên Firebase');
        } else {
          await FirebaseHelper().updateProduct(_editingId!, productData);
          _showSnackBar('Cập nhật thành công');
        }

        _clearForm();
        _loadData();
      } catch (e) {
        _showSnackBar('Lỗi thao tác: $e', isError: true);
      }
    }
  }

  Future<void> _deleteProduct(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xác nhận'),
        content: const Text('Bạn muốn gỡ sản phẩm này khỏi Firebase?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseHelper().deleteProduct(id);
        _loadData();
        _showSnackBar('Đã xóa sản phẩm');
      } catch (e) {
        _showSnackBar('Lỗi xóa: $e', isError: true);
      }
    }
  }

  void _editProduct(Map<String, dynamic> product) {
    setState(() {
      _editingId = product['id'];
      _nameController.text = product['name'];
      _priceController.text = product['price'].toString();
      _imageController.text = product['image'] ?? '';
      _descriptionController.text = product['description'] ?? '';
      _selectedCategoryId = product['categoryId'];
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _nameController.clear();
      _priceController.clear();
      _imageController.clear();
      _descriptionController.clear();
      _selectedCategoryId = null;
    });
  }

  String _getCategoryName(String? categoryId) {
    if (categoryId == null) return 'N/A';
    final category = _categories.firstWhere(
          (cat) => cat['id'] == categoryId,
      orElse: () => {'name': 'Unknown'},
    );
    return category['name'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        title: const Text('Quản Lý Kho Hàng', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(context: context, userInfo: null, selectedIndex: null, showSelected: false),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepOrange))
          : SingleChildScrollView(
        child: Column(
          children: [
            // Form Section với Header Gradient
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.deepOrange,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 10,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            _editingId == null ? 'THÔNG TIN SẢN PHẨM MỚI' : 'CẬP NHẬT SẢN PHẨM',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange),
                          ),
                          const SizedBox(height: 20),
                          _buildTextField(_nameController, 'Tên sản phẩm', Icons.inventory_2_outlined),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _buildTextField(_priceController, 'Giá (VNĐ)', Icons.payments_outlined, isNumber: true)),
                              const SizedBox(width: 10),
                              Expanded(child: _buildCategoryDropdown()),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(_imageController, 'Tên file ảnh', Icons.image_search_outlined),
                          const SizedBox(height: 12),
                          _buildTextField(_descriptionController, 'Mô tả chi tiết', Icons.notes_outlined, maxLines: 2),
                          const SizedBox(height: 20),
                          _buildActionButtons(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // List Section Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.storage_rounded, color: Colors.deepOrange),
                  const SizedBox(width: 10),
                  Text(
                    'DANH SÁCH SẢN PHẨM (${_products.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),

            // Danh sách sản phẩm
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final prod = _products[index];
                return _buildProductListItem(prod);
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.deepOrange, size: 20),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.deepOrange, width: 1)),
      ),
      validator: (v) => v!.isEmpty ? 'Vui lòng nhập' : null,
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategoryId,
      decoration: InputDecoration(
        labelText: 'Danh mục',
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      items: _categories.map((c) => DropdownMenuItem(value: c['id'].toString(), child: Text(c['name'], style: const TextStyle(fontSize: 13)))).toList(),
      onChanged: (v) => setState(() => _selectedCategoryId = v),
      validator: (v) => v == null ? '!' : null,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_editingId != null)
          TextButton(onPressed: _clearForm, child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: _saveProduct,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
          ),
          child: Text(_editingId == null ? 'THÊM MỚI' : 'LƯU THAY ĐỔI', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildProductListItem(Map<String, dynamic> prod) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/products/${prod['image']}',
            width: 55, height: 55, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.orange[50], child: const Icon(Icons.inventory_2, color: Colors.orange)),
          ),
        ),
        title: Text(prod['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${currencyFormat.format(double.tryParse(prod['price'].toString()) ?? 0)} đ • ${_getCategoryName(prod['categoryId'])}',
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 13),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20), onPressed: () => _editProduct(prod)),
            IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20), onPressed: () => _deleteProduct(prod['id'])),
          ],
        ),
      ),
    );
  }
}