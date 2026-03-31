import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login.dart';
import 'product.dart';

const String baseUrl = "http://localhost/final_66704151/php_api/";

class HomePage2 extends StatefulWidget {
  const HomePage2({super.key});

  @override
  State<HomePage2> createState() => _HomePage2State();
}

class _HomePage2State extends State<HomePage2> {
  List products = [];
  List filteredProducts = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  /// ดึงข้อมูลจาก API
  Future<void> fetchProducts() async {
    try {
      debugPrint("🔗 Fetching from: ${baseUrl}get_equipment.php");
      final response = await http.get(Uri.parse("${baseUrl}get_equipment.php"));
      debugPrint("📡 Response: ${response.statusCode} - ${response.body}");
      if (response.statusCode == 200) {
        setState(() {
          products = json.decode(response.body);
          filteredProducts = products;
        });
      }
    } catch (e) {
      debugPrint("Error fetching products: $e");
    }
  }

  /// ค้นหาสินค้า
  void searchProduct(String keyword) {
    setState(() {
      filteredProducts = products.where((product) {
        final name = (product['eq_name'] ?? '').toString().toLowerCase();
        return name.contains(keyword.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 231, 238, 173),
      appBar: AppBar(
        title: const Text('หน้าแรก'),
        backgroundColor: const Color.fromARGB(255, 174, 175, 99),
        foregroundColor: Colors.white,
      ),
      drawer: _buildDrawer(context),
      body: _buildBody(),
    );
  }

  /// สร้าง Drawer (เมนูด้านข้าง)
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            accountName: Text('ญาณพัฒน์ เงินดี'),
            accountEmail: Text('66704151'),
            currentAccountPicture: CircleAvatar(
              child: Icon(Icons.person),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('หน้าแรก'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.menu_open),
            title: const Text('เข้าสู่ระบบ'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_open),
            title: const Text('อุปกรณ์'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RoomList(name: "")),
              );
            },
          ),
        ],
      ),
    );
  }

  /// สร้าง Body (แสดงรายการสินค้า)
  Widget _buildBody() {
    return Column(
      children: [
        // ช่องค้นหา
        Padding(
          padding: const EdgeInsets.all(10),
          child: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: "ค้นหาอุปกรณ์...",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: searchProduct,
          ),
        ),
        // รายการอุปกรณ์
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text("ไม่มีข้อมูลอุปกรณ์"))
              : ListView.builder(
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: Image.network(
                          "${baseUrl}images/${product['image']}",
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                        title: Text(
                          product['eq_name'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "จำนวน: ${product['num']} เครื่อง\n${product['detail'] ?? ''}",
                          maxLines: 2,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
