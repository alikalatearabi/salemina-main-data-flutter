import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:main_app/screens/product_page/add_product_to_library/product_image_upload_service.dart';
import 'package:main_app/services/profile_service.dart';

class EditPersonalInfo extends StatefulWidget {
  final int userId;

  /// Prefill from `GET /api/users/me` when opened from profile (Step 1).
  final String? initialName;
  final String? initialPhone;
  final String? initialEmail;
  final String? initialAvatarUrl;

  const EditPersonalInfo({
    Key? key,
    required this.userId,
    this.initialName,
    this.initialPhone,
    this.initialEmail,
    this.initialAvatarUrl,
  }) : super(key: key);

  @override
  State<EditPersonalInfo> createState() => _EditPersonalInfoState();
}

class _EditPersonalInfoState extends State<EditPersonalInfo> {
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  File? _imageFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName?.trim() ?? '');
    phoneController = TextEditingController(text: widget.initialPhone?.trim() ?? '');
    emailController = TextEditingController(text: widget.initialEmail?.trim() ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  String _messageFromException(Object e) {
    final s = e.toString();
    const prefix = 'Exception: Failed to update profile (';
    final i = s.indexOf(prefix);
    if (i == -1) {
      return s.replaceFirst('Exception: ', '');
    }
    final rest = s.substring(i + prefix.length);
    final colon = rest.indexOf('): ');
    if (colon == -1) {
      return s;
    }
    final body = rest.substring(colon + 3);
    try {
      final map = jsonDecode(body) as Map<String, dynamic>?;
      if (map == null) {
        return body;
      }
      final msg = map['message'];
      if (msg is List) {
        return msg.join('\n');
      }
      if (msg != null) {
        return msg.toString();
      }
    } catch (_) {}
    return body;
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      final nameTrim = nameController.text.trim();
      final emailTrim = emailController.text.trim();
      final avatarUrl = _imageFile == null
          ? null
          : await ProductImageUploadService.uploadProductImage(_imageFile!);
      await ProfileService.updateProfile(
        widget.userId,
        name: nameTrim.isEmpty ? null : nameTrim,
        email: emailTrim.isEmpty ? null : emailTrim,
        avatarUrl: avatarUrl,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_messageFromException(e))),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('انتخاب از گالری'),
                  onTap: () {
                    _pickImage(ImageSource.gallery);
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('گرفتن عکس با دوربین'),
                  onTap: () {
                    _pickImage(ImageSource.camera);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 25,
          left: 24,
          right: 24,
          top: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.elliptical(600, 50),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 50,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: const BoxDecoration(
                  color: Color(0xFFE3E6EA),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'اطلاعات حساب',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: _imageFile != null
                                ? FileImage(_imageFile!)
                                : (widget.initialAvatarUrl != null
                                    ? NetworkImage(widget.initialAvatarUrl!)
                                    : const AssetImage('assets/profile_avatar.png'))
                                as ImageProvider,
                          ),
                          border: const Border.fromBorderSide(
                            BorderSide(color: Color(0xFF018A08), width: 3),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF018A08),
                          ),
                          child: InkWell(
                            onTap: _showImageSourceActionSheet,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/camera.svg',
                                width: 18,
                                height: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              buildInfoField(
                label: 'نام و نام‌خانوادگی',
                controller: nameController,
              ),
              const SizedBox(height: 16),
              buildInfoField(
                label: 'شماره موبایل',
                controller: phoneController,
                enabled: false,
              ),
              const SizedBox(height: 16),
              buildInfoField(
                label: 'ایمیل',
                controller: emailController,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF018A08),
                  elevation: 0,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  minimumSize: Size(
                    MediaQuery.of(context).size.width * 0.88,
                    MediaQuery.of(context).size.height * 0.06,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_saving) ...[
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    const Text(
                      'تایید و ذخیره',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInfoField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade100,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade500),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}