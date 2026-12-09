import 'package:main_app/models/user_data.dart';
import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/activity_diet_page/activity_level_page.dart';
import 'package:main_app/utility/bmi_calculator.dart';
import 'package:main_app/utility/english_to_persian_number.dart';
import 'package:main_app/services/physical_attributes_service.dart';
import 'package:main_app/widgets/bmi_range_bar.dart';
import 'package:main_app/widgets/signup_back_button.dart';

class IdealWeightPage extends StatefulWidget {
  final int userId;
  final double weight;
  final int height;
  
  const IdealWeightPage({
    super.key, 
    required this.userId,
    required this.weight,
    required this.height,
  });

  @override
  IdealWeightPageState createState() => IdealWeightPageState();
}

class IdealWeightPageState extends State<IdealWeightPage> {
  bool _isButtonEnabled = true;
  bool _isLoading = false;
  int selectedWeight = 75;
  int selectedDecimal = 0;

  // Populate initial weight from parent widget
  @override
  void initState() {
    super.initState();
    final suggestedKg = BmiCalculator.weightFor(
      BmiCalculator.suggested,
      widget.height,
    );
    selectedWeight = suggestedKg.floor().clamp(30, 199);
    selectedDecimal =
        ((suggestedKg - selectedWeight) * 10).round().clamp(0, 9);
    final saved = UserData.getInstance(widget.userId).idealWeight;
    if (saved != null) {
      selectedWeight = saved.floor().clamp(30, 199);
      selectedDecimal = ((saved - selectedWeight) * 10).round().clamp(0, 9);
    }
  }

  // Submit physical attributes to the API
  Future<void> _submitPhysicalAttributes() async {
    setState(() {
      _isLoading = true;
      _isButtonEnabled = false;
    });

    try {
      await PhysicalAttributesService.submitPhysicalAttributes(
        userId: widget.userId,
        height: widget.height,
        weight: widget.weight,
        idealWeight: selectedWeight + (selectedDecimal * 0.1),
      );

      // Success - navigate to next page
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivityLevelPage(userId: widget.userId),
          ),
        );
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(friendlyError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isButtonEnabled = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 248, 248),
      body: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: ClipPath(
          clipper: ArcClipper(),
          child: Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.only(
              left: 30,
              right: 30,
              top: 60,
              bottom: 30,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  const Text(
                    "وزن ایده‌آل پیشنهادی بر اساس BMI سالم برای شما محاسبه شده است. می‌توانید وزن هدف خود را تغییر دهید.",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 17,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWeightField(),
                          const SizedBox(height: 20),
                          _buildBmiSection(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isButtonEnabled ? _submitPhysicalAttributes : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isButtonEnabled
              ? const Color(0xFF018A08)
              : const Color(0xFF9AA5B1),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: _isLoading 
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Padding(
                padding: EdgeInsets.only(top: 3),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                ),
              ),
        label: const Text(
          "تایید و ادامه",
          style: TextStyle(
            color: Colors.white,
            fontSize: 23,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: const SignupOnboardingHeader(
        title: "وزن ایده‌آل",
        stepLabel: "۶ از ۱۲",
      ),
    );
  }

  Widget _buildWeightField() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildListWheel(
                  itemCount: 10,
                  initialItem: selectedDecimal,
                  onSelectedItemChanged: (index) => setState(() {
                    selectedDecimal = index;
                  }),
                  itemBuilder: (context, index) => _buildWeightItem(index),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  child: const Text(
                    ".",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildListWheel(
                  itemCount: 200,
                  initialItem: selectedWeight,
                  onSelectedItemChanged: (index) => setState(() {
                    selectedWeight = index;
                  }),
                  itemBuilder: (context, index) => _buildWeightItem(index),
                ),
                const SizedBox(width: 10),
                Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  child: const Text(
                    "کیلوگرم",
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF657381),
                    ),
                  ),
                ),
              ],
            ),
            IgnorePointer(
              child: Container(
                margin: const EdgeInsets.only(bottom: 18),
                width: MediaQuery.of(context).size.width * 0.8,
                height: 50,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF018A08), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildBmiSection() {
    final currentBmi = BmiCalculator.value(widget.weight, widget.height);
    final targetWeight = selectedWeight + (selectedDecimal * 0.1);
    final targetBmi = BmiCalculator.value(targetWeight, widget.height);
    final minKg = BmiCalculator.weightFor(
      BmiCalculator.healthyMin,
      widget.height,
    );
    final maxKg = BmiCalculator.weightFor(
      BmiCalculator.healthyMax,
      widget.height,
    );
    final suggestedKg = BmiCalculator.weightFor(
      BmiCalculator.suggested,
      widget.height,
    );
    final inRange = BmiCalculator.isHealthy(targetBmi);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BmiRangeBar(bmi: currentBmi, targetBmi: targetBmi),
        const SizedBox(height: 16),
        Text(
          'محدوده وزن سالم شما ${toPersianNumber(minKg.toStringAsFixed(1))} تا ${toPersianNumber(maxKg.toStringAsFixed(1))} کیلوگرم است. وزن پیشنهادی سالمینا: ${toPersianNumber(suggestedKg.toStringAsFixed(1))} کیلوگرم.',
          textAlign: TextAlign.start,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF657381),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          inRange
              ? 'وزن هدف شما در محدوده سبز (سالم) قرار دارد.'
              : 'وزن هدف انتخاب‌شده خارج از محدوده سبز است. بهتر است هدف را در بازه سالم نگه دارید.',
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: inRange ? const Color(0xFF018A08) : const Color(0xFFF2506E),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildWeightItem(int value) {
    return Text(
      toPersianNumber(value.toString()),
      style: TextStyle(
        fontSize:
            (value == selectedWeight || value == selectedDecimal) ? 27 : 22,
        color: (value == selectedWeight || value == selectedDecimal)
            ? const Color(0xFF232A34)
            : const Color(0xFF657381),
      ),
    );
  }

  Widget _buildListWheel({
    required int itemCount,
    required int initialItem,
    required ValueChanged<int> onSelectedItemChanged,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return SizedBox(
      width: 80,
      height: 150,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 50,
        diameterRatio: 1.5,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onSelectedItemChanged,
        controller: FixedExtentScrollController(initialItem: initialItem),
        childDelegate: ListWheelChildBuilderDelegate(
          builder: itemBuilder,
          childCount: itemCount,
        ),
      ),
    );
  }
}

class ArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 30);
    path.quadraticBezierTo(size.width / 2, 0, size.width, 30);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
