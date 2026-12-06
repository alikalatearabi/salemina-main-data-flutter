import 'package:main_app/utility/friendly_error.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';

import 'create_product_service.dart';
import 'cluster_picker.dart';
import 'product_image_upload_service.dart';
import '../../search_page/cluster_ranking_service.dart';

class ProductScanModal extends StatefulWidget {
  /// When set (e.g. after a failed catalog lookup), prefills the barcode field.
  final String? scannedBarcode;

  const ProductScanModal({super.key, this.scannedBarcode});

  @override
  State<ProductScanModal> createState() => _ProductScanModalState();
}

class _ProductScanModalState extends State<ProductScanModal> {
  final _formKeyAddProduct = GlobalKey<FormState>();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _productDescriptionController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _calorieController = TextEditingController();
  final TextEditingController _sugarController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _saltController = TextEditingController();
  final TextEditingController _transFatController = TextEditingController();
  final TextEditingController _perController = TextEditingController();
  final TextEditingController _stateOfMatterController = TextEditingController();

  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;
  List<ClusterSummary> _clusters = [];
  bool _loadingClusters = true;
  String? _clusterLoadError;
  String? _selectedCluster;
  String? _selectedChildCluster;

  List<ClusterPickerOption> get _clusterOptions => _clusters
      .map(
        (c) => ClusterPickerOption(
          value: c.cluster,
          productCount: c.productCount,
        ),
      )
      .toList(growable: false);

  List<ClusterPickerOption> _childOptionsFor(String? clusterName) {
    if (clusterName == null || clusterName.isEmpty) return const [];
    ClusterSummary? match;
    for (final c in _clusters) {
      if (c.cluster == clusterName) {
        match = c;
        break;
      }
    }
    if (match == null) return const [];

    final children = match.childClusters;
    if (children.isEmpty ||
        (children.length == 1 && children.first.childCluster == match.cluster)) {
      return [
        ClusterPickerOption(
          value: match.cluster,
          productCount: match.productCount,
        ),
      ];
    }
    return children
        .map(
          (c) => ClusterPickerOption(
            value: c.childCluster,
            productCount: c.productCount,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _loadClusters() async {
    setState(() {
      _loadingClusters = true;
      _clusterLoadError = null;
    });
    try {
      final list = await ClusterRankingService.fetchClusters();
      if (!mounted) return;
      setState(() {
        _clusters = list;
        _loadingClusters = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _clusterLoadError = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
        _loadingClusters = false;
      });
    }
  }

  void _onClusterSelected(String? cluster) {
    setState(() {
      _selectedCluster = cluster;
      _selectedChildCluster = null;
      final children = _childOptionsFor(cluster);
      if (children.length == 1) {
        _selectedChildCluster = children.first.value;
      }
    });
  }

  double? _parseDoubleField(String raw) {
    final s = _normalizeNumber(raw);
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  int? _parseIntField(String raw) {
    final s = _normalizeNumber(raw);
    if (s.isEmpty) return null;
    return int.tryParse(s);
  }

  /// Converts Persian/Arabic digits and decimal separators to ASCII.
  String _normalizeNumber(String raw) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buf = StringBuffer();
    for (final rune in raw.trim().runes) {
      final ch = String.fromCharCode(rune);
      final pi = persian.indexOf(ch);
      if (pi >= 0) {
        buf.write(pi);
        continue;
      }
      final ai = arabic.indexOf(ch);
      if (ai >= 0) {
        buf.write(ai);
        continue;
      }
      if (ch == '٫' || ch == ',') {
        buf.write('.');
        continue;
      }
      buf.write(ch);
    }
    return buf.toString();
  }

  void _putString(Map<String, dynamic> body, String key, TextEditingController c) {
    final v = c.text.trim();
    if (v.isNotEmpty) body[key] = v;
  }

  void _putDouble(Map<String, dynamic> body, String key, TextEditingController c) {
    final v = _parseDoubleField(c.text);
    if (v != null) body[key] = v;
  }

  void _putInt(Map<String, dynamic> body, String key, TextEditingController c) {
    final v = _parseIntField(c.text);
    if (v != null) body[key] = v;
  }

  void _showSubmitError(String message) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ثبت ناموفق', textAlign: TextAlign.right),
        content: Text(message, textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('باشه'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitProduct() async {
    final form = _formKeyAddProduct.currentState;
    if (form == null) {
      _showSubmitError('فرم آماده نیست. لطفا دوباره تلاش کنید.');
      return;
    }
    if (!form.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'لطفا فیلدهای الزامی را تکمیل کنید.',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
      return;
    }
    if (_selectedCluster == null || _selectedCluster!.trim().isEmpty) {
      _showSubmitError('لطفا خوشه را از لیست انتخاب کنید.');
      return;
    }
    if (_selectedChildCluster == null || _selectedChildCluster!.trim().isEmpty) {
      _showSubmitError('لطفا زیرخوشه را از لیست انتخاب کنید.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final body = <String, dynamic>{
        'barcode': _barcodeController.text.trim(),
        'productName': _productNameController.text.trim(),
        'cluster': _selectedCluster!.trim(),
        'childCluster': _selectedChildCluster!.trim(),
      };

      _putString(body, 'productDescription', _productDescriptionController);
      _putString(body, 'brand', _brandController);

      if (_selectedImageFile != null) {
        final imageUrl =
            await ProductImageUploadService.uploadProductImage(_selectedImageFile!);
        body['pictureNew'] = imageUrl;
      }

      _putDouble(body, 'calorie', _calorieController);
      _putDouble(body, 'sugar', _sugarController);
      _putDouble(body, 'fat', _fatController);
      _putDouble(body, 'salt', _saltController);
      _putDouble(body, 'transfattyAcids', _transFatController);
      _putDouble(body, 'per', _perController);
      _putInt(body, 'stateOfMatter', _stateOfMatterController);

      await CreateProductService.create(body);

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3),
          backgroundColor: const Color(0xFF323232),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF284740),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/ic_check.svg',
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF4BD772),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                const Flexible(
                  child: Text(
                    'محصول با موفقیت ثبت شد.',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      final msg = e is CreateProductConflictException
          ? e.message
          : e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      _showSubmitError(msg.isEmpty ? 'خطای ناشناخته در ثبت محصول' : msg);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showImageSourceActionSheet(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Directionality( // برای راست چین شدن محتوای این شیت
            textDirection: TextDirection.rtl,
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('دوربین'),
                  onTap: () {
                    _pickImage(ImageSource.camera);
                    Navigator.of(ctx).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('گالری'),
                  onTap: () {
                    _pickImage(ImageSource.gallery);
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 2048,
        maxHeight: 2048,
        requestFullMetadata: false,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if(mounted){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e), textDirection: TextDirection.rtl)),
        );
      }
    }
  }


  Widget _buildAddProductUI() {
    final media = MediaQuery.of(context);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: media.size.height * 0.9,
          ),
          padding: const EdgeInsets.only(top: 20.0, left: 20, right: 20, bottom: 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.elliptical(600, 50)),
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
          key: _formKeyAddProduct,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 40),
                  const Text('افزودن محصول', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('لطفا برای ثبت محصول، اطلاعات زیر را وارد کنید.', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 14, color: Colors.black54,)),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _barcodeController,
                textDirection: TextDirection.ltr,
                readOnly: widget.scannedBarcode != null &&
                    widget.scannedBarcode!.trim().isNotEmpty,
                decoration: InputDecoration(
                  labelText: 'بارکد',
                  hintText: 'بارکد محصول',
                  hintTextDirection: TextDirection.rtl,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF018A08)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'لطفا بارکد را وارد کنید';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => _showImageSourceActionSheet(context),
                child: DottedBorder(
                  color: Colors.green,
                  strokeWidth: 1.5,
                  dashPattern: const [6, 3],
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(12),
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0x14018A08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _selectedImageFile == null
                        ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset('assets/icons/ic_cloud_upload.svg', width: 40, height: 40, colorFilter: const ColorFilter.mode(Color(0xFF018A08), BlendMode.srcIn)),
                        const SizedBox(height: 8),
                        const Text('عکس مشخصات محصول', style: TextStyle(color: Color(0xFF018A08), )),
                      ],
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.file(_selectedImageFile!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _productNameController,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'نام محصول',
                  hintTextDirection: TextDirection.rtl,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF018A08))),
                ),
                style: const TextStyle(),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'لطفا نام محصول را وارد کنید';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _productDescriptionController,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'توضیحات محصول (اختیاری)',
                  hintTextDirection: TextDirection.rtl,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF018A08))),
                ),
                style: const TextStyle(),
              ),
              const SizedBox(height: 16),
              if (_loadingClusters)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_clusterLoadError != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'بارگذاری خوشه‌ها ناموفق بود.',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: _loadClusters,
                      child: const Text('تلاش مجدد'),
                    ),
                  ],
                )
              else ...[
                ClusterPickerField(
                  key: ValueKey('cluster_$_selectedCluster'),
                  label: 'خوشه',
                  sheetTitle: 'انتخاب خوشه',
                  searchHint: 'جستجوی خوشه…',
                  options: _clusterOptions,
                  value: _selectedCluster,
                  onChanged: _onClusterSelected,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'لطفا خوشه را انتخاب کنید' : null,
                ),
                const SizedBox(height: 12),
                ClusterPickerField(
                  key: ValueKey('child_${_selectedCluster}_$_selectedChildCluster'),
                  label: 'زیرخوشه',
                  sheetTitle: 'انتخاب زیرخوشه',
                  searchHint: 'جستجوی زیرخوشه…',
                  options: _childOptionsFor(_selectedCluster),
                  value: _selectedChildCluster,
                  enabled: _selectedCluster != null && _clusterOptions.isNotEmpty,
                  onChanged: (v) => setState(() => _selectedChildCluster = v),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'لطفا زیرخوشه را انتخاب کنید' : null,
                ),
              ],
              const SizedBox(height: 12),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  'اطلاعات تکمیلی (اختیاری)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF464E59),
                  ),
                ),
                children: [
                  TextFormField(
                    controller: _brandController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: 'برند',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF018A08)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      'مقادیر تغذیه‌ای (عدد اعشاری مجاز)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _calorieController,
                          textDirection: TextDirection.ltr,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'کالری',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _sugarController,
                          textDirection: TextDirection.ltr,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'قند',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _fatController,
                          textDirection: TextDirection.ltr,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'چربی',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _saltController,
                          textDirection: TextDirection.ltr,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'نمک',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _transFatController,
                    textDirection: TextDirection.ltr,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'اسید چرب ترانس',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF018A08)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _perController,
                          textDirection: TextDirection.ltr,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'per (گرم/واحد)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stateOfMatterController,
                          textDirection: TextDirection.ltr,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'stateOfMatter (عدد صحیح)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF018A08)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF018A08),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  minimumSize: Size(MediaQuery.of(context).size.width * 0.87, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'تأیید و ثبت محصول',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadClusters();
    final code = widget.scannedBarcode?.trim();
    if (code != null && code.isNotEmpty) {
      _barcodeController.text = code;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget currentWidget;
    currentWidget = _buildAddProductUI();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: currentWidget,
    );
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _productNameController.dispose();
    _productDescriptionController.dispose();
    _brandController.dispose();
    _calorieController.dispose();
    _sugarController.dispose();
    _fatController.dispose();
    _saltController.dispose();
    _transFatController.dispose();
    _perController.dispose();
    _stateOfMatterController.dispose();
    super.dispose();
  }
}

class CornerPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool isTopLeft, isTopRight, isBottomLeft, isBottomRight;

  CornerPainter({
    required this.color,
    this.strokeWidth = 5.0,
    this.isTopLeft = false,
    this.isTopRight = false,
    this.isBottomLeft = false,
    this.isBottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round; // گرد کردن انتهای خطوط

    final path = Path();
    final double L = size.width; // طول خطوط گوشه

    if (isTopLeft) {
      path.moveTo(L, 0); path.lineTo(0, 0); path.lineTo(0, L);
    } else if (isTopRight) {
      path.moveTo(0, 0); path.lineTo(L, 0); path.lineTo(L, L);
    } else if (isBottomLeft) {
      path.moveTo(0, L); path.lineTo(0, 0); path.lineTo(L, 0);
    } else if (isBottomRight) {
      path.moveTo(L, L); path.lineTo(0, L); path.lineTo(0, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CornerPainter oldDelegate) => false;
}