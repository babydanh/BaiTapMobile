import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiExampleWidget extends StatefulWidget {
  const ApiExampleWidget({super.key});
  @override
  State<ApiExampleWidget> createState() => _ApiExampleWidgetState();
}

class _ApiExampleWidgetState extends State<ApiExampleWidget> {
  // Danh sách chứa URL của 10 hình ảnh chó ngẫu nhiên
  List<String> _dogImages = [];
  bool _loading = false;
  String? _errorMessage;

  // Hàm gọi Dog API để lấy dữ liệu hình ảnh
  Future<void> fetchDogImages() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
      _dogImages = [];
    });

    try {
      // Gọi API lấy 10 ảnh ngẫu nhiên cùng lúc để load được nhiều thông tin
      final response = await http.get(
        Uri.parse('https://dog.ceo/api/breeds/image/random/10'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          // Ép kiểu danh sách URL từ trường 'message' của Dog API
          _dogImages = List<String>.from(data['message']);
          _loading = false;
        });
      } else {
        throw Exception('Lỗi Server: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải ảnh. Vui lòng kiểm tra mạng!\n($e)';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nút bấm thiết kế nổi bật cho bài thi
        ElevatedButton.icon(
          onPressed: _loading ? null : fetchDogImages,
          icon: const Icon(Icons.pets),
          label: Text(_loading ? 'Đang tải ảnh...' : 'Tải 10 ảnh Dog ngẫu nhiên'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),

        const SizedBox(height: 16),

        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_errorMessage != null)
          Text(_errorMessage!, style: const TextStyle(color: Colors.red))
        else if (_dogImages.isNotEmpty)
          // Sử dụng GridView để hiển thị nhiều ảnh một cách chuyên nghiệp
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Hiển thị 2 cột
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: _dogImages.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _dogImages[index],
                      fit: BoxFit.cover,
                      // Xử lý khi ảnh đang tải
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      // Xử lý khi ảnh bị lỗi link
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
      ],
    );
  }
}