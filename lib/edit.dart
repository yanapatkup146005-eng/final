import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const String baseUrl = "http://localhost/final_66704151/php_api/";

class EditEquipmentPage extends StatefulWidget {
  final Map equipmentData;
  const EditEquipmentPage({super.key, required this.equipmentData});

  @override
  State<EditEquipmentPage> createState() => _EditEquipmentPageState();
}

class _EditEquipmentPageState extends State<EditEquipmentPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController numController;
  late TextEditingController detailController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // กำหนดค่าเริ่มต้น
    nameController = TextEditingController(text: widget.equipmentData['eq_name'] ?? '');
    numController = TextEditingController(text: widget.equipmentData['num']?.toString() ?? '');
    detailController = TextEditingController(text: widget.equipmentData['detail'] ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    numController.dispose();
    detailController.dispose();
    super.dispose();
  }

  /// บันทึกการแก้ไข
  Future<void> updateData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      debugPrint("🔄 Updating equipment ID: ${widget.equipmentData['id']}");
      
      final response = await http.post(
        Uri.parse("${baseUrl}update_equipment.php"),
        body: {
          "id": widget.equipmentData['id'].toString(),
          "eq_name": nameController.text,
          "num": numController.text,
          "detail": detailController.text,
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint("📡 Update Response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == "success") {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("แก้ไขแล้ว"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          throw Exception(data['message']);
        }
      } else {
        throw Exception("HTTP ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Update error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("เกิดข้อผิดพลาด: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("แก้ไขอุปกรณ์"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ชื่ออุปกรณ์
              _buildInputLabel("ชื่ออุปกรณ์"),
              TextFormField(
                controller: nameController,
                decoration: _inputDecoration("ชื่ออุปกรณ์"),
                validator: (value) => value!.isEmpty ? "กรุณากรอกชื่ออุปกรณ์" : null,
              ),
              const SizedBox(height: 15),

              // จำนวน
              _buildInputLabel("จำนวน"),
              TextFormField(
                controller: numController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("จำนวน"),
                validator: (value) => value!.isEmpty ? "กรุณากรอกจำนวน" : null,
              ),
              const SizedBox(height: 15),

              // รายละเอียด
              _buildInputLabel("รายละเอียด"),
              TextFormField(
                controller: detailController,
                maxLines: 4,
                decoration: _inputDecoration("รายละเอียด"),
              ),
              const SizedBox(height: 30),

              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : updateData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "บันทึก",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ),
    );
  }
}