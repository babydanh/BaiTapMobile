import 'package:flutter/material.dart';
import '../data/firebase_helper.dart';
import '../widgets/app_drawer.dart';

class FirebaseCategoryManagerScreen extends StatefulWidget {
  const FirebaseCategoryManagerScreen({super.key});

  @override
  State<FirebaseCategoryManagerScreen> createState() =>
      _FirebaseCategoryManagerScreenState();
}

class _FirebaseCategoryManagerScreenState
    extends State<FirebaseCategoryManagerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _imageController = TextEditingController();
  String? _editingId;
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final data = await FirebaseHelper().getCategories();
      setState(() {
        _categories = data;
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      try {
        if (_editingId == null) {
          await FirebaseHelper().insertCategory({
            'name': _nameController.text,
            'image': _imageController.text,
          });
          _showSnackBar('Thêm danh mục thành công!');
        } else {
          await FirebaseHelper().updateCategory(_editingId!, {
            'name': _nameController.text,
            'image': _imageController.text,
          });
          _showSnackBar('Cập nhật thành công!');
        }
        _cancelEdit();
        _loadCategories();
      } catch (e) {
        _showSnackBar('Lỗi: $e', isError: true);
      }
    }
  }

  Future<void> _deleteCategory(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Xác nhận xóa'),
        content: const Text('Tất cả sản phẩm trong danh mục này cũng sẽ bị xóa. Bạn chắc chắn chứ?'),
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
        await FirebaseHelper().deleteCategory(id);
        _loadCategories();
        _showSnackBar('Đã xóa danh mục');
      } catch (e) {
        _showSnackBar('Lỗi: $e', isError: true);
      }
    }
  }

  void _editCategory(Map<String, dynamic> category) {
    setState(() {
      _editingId = category['id'];
      _nameController.text = category['name'];
      _imageController.text = category['image'] ?? '';
    });
    // Tự động cuộn lên đầu để sửa
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _nameController.clear();
      _imageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        title: const Text('Quản lý Danh mục', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadCategories),
        ],
      ),
      drawer: AppDrawer(context: context, userInfo: null, selectedIndex: null, showSelected: false),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepOrange))
          : Column(
        children: [
          // Khu vực Nhập liệu (Input Section)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        _editingId == null ? 'THÊM MỚI' : 'CHỈNH SỬA',
                        style: TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Tên danh mục',
                          prefixIcon: const Icon(Icons.category_outlined),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        validator: (v) => v!.isEmpty ? 'Không được để trống' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _imageController,
                        decoration: InputDecoration(
                          labelText: 'Link hình ảnh/Asset name',
                          prefixIcon: const Icon(Icons.image_outlined),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (_editingId != null)
                            OutlinedButton(
                              onPressed: _cancelEdit,
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Hủy'),
                            ),
                          ElevatedButton.icon(
                            onPressed: _saveCategory,
                            icon: Icon(_editingId == null ? Icons.add_circle : Icons.check_circle),
                            label: Text(_editingId == null ? 'THÊM DANH MỤC' : 'CẬP NHẬT'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Danh sách hiển thị
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _categories.isEmpty
                  ? const Center(child: Text('Danh sách trống'))
                  : ListView.builder(
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: cat['image'] != null && cat['image'] != ''
                              ? Image.asset(
                            'assets/images/${cat['image']}',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: Colors.orange),
                          )
                              : const Icon(Icons.category, color: Colors.orange),
                        ),
                      ),
                      title: Text(
                        cat['name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Text('Mã: ${cat['id']}', style: TextStyle(color: Colors.grey[600])),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note, color: Colors.blue),
                            onPressed: () => _editCategory(cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                            onPressed: () => _deleteCategory(cat['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}