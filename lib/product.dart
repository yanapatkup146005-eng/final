import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'homepage.dart';
import 'edit.dart';
import 'add.dart';

//////////////////////////////////////////////////////////////
// API URL (กำหนดเป็น global ไว้ใช้ในไฟล์อื่นได้)
//////////////////////////////////////////////////////////////

const String baseUrl = "http://localhost/final_66704151/php_api/";

class RoomList extends StatefulWidget {
  final String name;
  const RoomList({super.key, required this.name});

  @override
  State<RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList> {
  List rooms = [];
  List filteredRooms = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchRooms();
  }

  /// ดึงข้อมูลอุปกรณ์/ห้องประชุม
  Future<void> fetchRooms() async {
    setState(() => isLoading = true);
    try {
      debugPrint("🔗 Fetching from: ${baseUrl}get_equipment.php");
      final response = await http
          .get(Uri.parse("${baseUrl}get_equipment.php"))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception("Connection timeout"),
          );

      debugPrint("📡 Response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        try {
          var data = json.decode(response.body);
          setState(() {
            rooms = data is List ? data : [];
            filteredRooms = rooms;
            isLoading = false;
          });
          debugPrint("✅ Loaded ${rooms.length} items");
        } catch (parseError) {
          throw Exception("JSON parse error: $parseError");
        }
      } else {
        throw Exception(
          "HTTP ${response.statusCode}: ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      debugPrint("❌ Error fetching rooms: $e");
      setState(() => isLoading = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ไม่สามารถโหลดข้อมูลได้: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ฟังก์ชันลบข้อมูล
  /// ฟังก์ชันลบข้อมูล
  Future<void> deleteRoom(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: const Text("คุณแน่ใจหรือไม่ว่าต้องการลบรายการนี้?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ยกเลิก"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("ลบ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        debugPrint("🗑️ Deleting equipment with ID: $id");
        final response = await http.post(
          Uri.parse("${baseUrl}delete_room.php"),
          body: {"id": id},
        );
        debugPrint("📡 Delete Response: ${response.statusCode} - ${response.body}");
        
        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          if (data['status'] == "success") {
            fetchRooms();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("ลบข้อมูลสำเร็จแล้ว"),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } else {
            throw Exception(data['message']);
          }
        }
      } catch (e) {
        debugPrint("❌ Delete error: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("เกิดข้อผิดพลาด: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // ค้นหาอุปกรณ์
  void searchRoom(String keyword) {
    setState(() {
      filteredRooms = rooms.where((room) {
        final name = (room['eq_name'] ?? '').toString().toLowerCase();
        return name.contains(keyword.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Equipment List"),
        actions: [
          Center(child: Text("Welcome, ${widget.name}  ")),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage2()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ช่องค้นหา (Search Bar)
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search equipment",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: searchRoom,
            ),
          ),
          // รายการอุปกรณ์
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : filteredRooms.isEmpty
                    ? const Center(child: Text("ไม่มีข้อมูลอุปกรณ์"))
                    : ListView.builder(
                    itemCount: filteredRooms.length,
                    itemBuilder: (context, index) {
                      final room = filteredRooms[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              "${baseUrl}images/${room['image']}",
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported, size: 50),
                            ),
                          ),
                          title: Text(
                            room['eq_name'] ?? 'ไม่มีชื่อ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              room['detail'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // ปุ่มเมนู 3 จุด (แก้ไข/ลบ)
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditEquipmentPage(
                                      equipmentData: room,
                                    ),
                                  ),
                                ).then((result) {
                                  if (result == true) {
                                    fetchRooms(); // refresh เมื่อแก้สำเร็จ
                                  }
                                });
                              } else if (value == 'delete') {
                                deleteRoom(room['id'].toString());
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text("แก้ไข"),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  "ลบ",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // ปุ่มเพิ่มข้อมูล (+)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple[50], // สีตามรูปตัวอย่าง
        child: const Icon(Icons.add, color: Colors.deepPurple),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEquipmentPage()),
          ).then((value) => fetchRooms());
        },
      ),
    );
  }
}