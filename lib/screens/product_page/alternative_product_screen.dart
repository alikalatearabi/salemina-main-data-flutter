import 'package:flutter/material.dart';

import 'alternative_product.dart';
import 'alternative_product_item.dart';
import 'alternatives_empty_placeholder.dart';

class AlternativeProductScreen extends StatefulWidget {
  final List<AlternativeProduct> alternatives;
  final bool personalized;
  final String? rankingProfileLabel;
  final String? consumedBarcode;

  const AlternativeProductScreen({
    super.key,
    required this.alternatives,
    this.personalized = false,
    this.rankingProfileLabel,
    this.consumedBarcode,
  });

  @override
  State<AlternativeProductScreen> createState() => _AlternativeProductScreenState();
}

class _AlternativeProductScreenState extends State<AlternativeProductScreen> {
  int selectedCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.08,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'محصولات جایگزین',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.only(right: 24.0, left: 24, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.personalized &&
                widget.rankingProfileLabel != null &&
                widget.rankingProfileLabel!.isNotEmpty) ...[
              Text(
                'پیشنهاد شخصی بر اساس: ${widget.rankingProfileLabel}',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Color(0xFF018A08),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: widget.alternatives.isEmpty
                  ? AlternativesEmptyPlaceholder(
                      personalized: widget.personalized,
                      rankingProfileLabel: widget.rankingProfileLabel,
                    )
                  : ListView.separated(
                      itemCount: widget.alternatives.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 20,
                        color: Color(0xFFE8EBEF),
                      ),
                      itemBuilder: (context, index) {
                        return AlternativeProductItem(
                          product: widget.alternatives[index],
                          consumedBarcode: widget.consumedBarcode,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

}