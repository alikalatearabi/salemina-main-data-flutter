import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ProductSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback onScanTapped;

  const ProductSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onScanTapped,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF7F8F9),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: onScanTapped,
                icon: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: SvgPicture.asset(
                    'assets/icons/scan.svg',
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF464E59),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              suffixIconConstraints: const BoxConstraints(
                maxHeight: 48,
                maxWidth: 48,
              ),
              hintText: 'جستجو محصول',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
            cursorColor: Colors.black,
          ),
        ),
      ],
    );
  }
}
