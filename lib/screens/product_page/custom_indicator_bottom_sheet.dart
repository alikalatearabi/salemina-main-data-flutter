import 'package:flutter/material.dart';

class CustomIndicatorBottomSheet extends StatefulWidget {
  final String title;
  final String description;
  final double minValue;
  final double maxValue;
  final double initialValue;
  final ValueChanged<double>? onValueChanged;

  const CustomIndicatorBottomSheet({
    Key? key,
    required this.title,
    required this.description,
    required this.minValue,
    required this.maxValue,
    required this.initialValue,
    this.onValueChanged,
  }) : super(key: key);

  @override
  State<CustomIndicatorBottomSheet> createState() => _CustomIndicatorBottomSheetState();
}

class _CustomIndicatorBottomSheetState extends State<CustomIndicatorBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
      decoration:  const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.elliptical(600,50),
        ),
      ),
      child: Column(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 5,
            width: 50,
            decoration:  const BoxDecoration(
              color: Color(0xFFE3E6EA),
              borderRadius: BorderRadius.all(
                 Radius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 40,),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: Text(
                    widget.description,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF018A08).withOpacity(0.16),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size(
                MediaQuery.of(context).size.width * 0.87692307692307692307692307692308,
                MediaQuery.of(context).size.height * 0.06106870229007633587786259541985,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "متوجه شدم",
                  style: TextStyle(
                    color: Color(0xFF015B05),
                    fontSize: 14,
                    fontWeight: FontWeight.w600
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
