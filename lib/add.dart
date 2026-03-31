import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';

class AddEquipmentPage extends StatefulWidget {
  const AddEquipmentPage({super.key});

  @override
  State<AddEquipmentPage> createState() => _AddEquipmentPageState();
}

class _AddEquipmentPageState extends State<AddEquipmentPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  
  final TextEditingController nameController = TextEditingController();
  final TextEditingController numController = TextEditingController();
  final TextEditingController detailController = TextEditingController();
  
  File? selectedImage;
  bool isLoading = false;

  /// เลือกรูปภาพจากแกลเลอรี่
  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  /// บันทึกอุปกรณ์พร้อมอัปโหลดรูปภาพ
  Future<void> saveEquipment() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("กรุณาเลือกรูปภาพ"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("http://localhost/final_66704151/php_api/add_equipment.php"),
      );

      request.fields['eq_name'] = nameController.text;
      request.fields['num'] = numController.text;
      request.fields['detail'] = detailController.text;

      // อัปโหลดไฟล์รูปภาพ
      request.files.add(
        await http.MultipartFile.fromPath('image', selectedImage!.path),
      );

      var response = await request.send();
      var responseData = await response.stream.transform(utf8.decoder).join();
      var data = jsonDecode(responseData);

      if (data['status'] == "success") {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("เพิ่มอุปกรณ์สำเร็จ"), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(data['message']);
      }
    } catch (e) {
      debugPrint("Error saving equipment: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("เพิ่มอุปกรณ์"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ส่วนเลือกรูปภาพ
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F4FF),
                    border: Border.all(color: Colors.black54),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: selectedImage != null
                      ? Image.file(selectedImage!, fit: BoxFit.cover)
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 50, color: Colors.black54),
                              SizedBox(height: 10),
                              Text("แตะเพื่อเลือกรูป", style: TextStyle(color: Colors.black54)),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // ช่องกรอกชื่ออุปกรณ์ (eq_name)
              _buildInputLabel("ชื่ออุปกรณ์"),
              TextFormField(
                controller: nameController,
                decoration: _inputDecoration("ชื่ออุปกรณ์"),
                validator: (value) => value!.isEmpty ? "กรุณากรอกชื่ออุปกรณ์" : null,
              ),
              const SizedBox(height: 15),

              // ช่องกรอกจำนวน (num)
              _buildInputLabel("จำนวน"),
              TextFormField(
                controller: numController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("จำนวน"),
                validator: (value) => value!.isEmpty ? "กรุณากรอกจำนวน" : null,
              ),
              const SizedBox(height: 15),

              // ช่องกรอกรายละเอียด (detail)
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
                  onPressed: isLoading ? null : saveEquipment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1EEF9),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: isLoading 
                    ? const CircularProgressIndicator()
                    : const Text("บันทึกอุปกรณ์", style: TextStyle(color: Color(0xFF6200EE), fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper สำหรับสร้างสไตล์ Input
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFFDFBFF),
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