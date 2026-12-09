import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/home_page/view/home_page.dart';
import 'package:main_app/models/user_data.dart';
import 'package:main_app/services/water_intake_service.dart';
import 'package:main_app/widgets/signup_back_button.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

class WaterIntakePage extends StatefulWidget {
  final int userId;
  
  const WaterIntakePage({super.key, required this.userId});

  @override
  WaterIntakePageState createState() => WaterIntakePageState();
}

class WaterIntakePageState extends State<WaterIntakePage> {
  int selectedGlass = 8;
  bool isSubmitting = false;
  late final FixedExtentScrollController _wheel;

  @override
  void initState() {
    super.initState();
    selectedGlass = (UserData.getInstance(widget.userId).waterIntake ?? 8).clamp(1, 12);
    _wheel = FixedExtentScrollController(initialItem: selectedGlass - 1);
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Stack(
          children: [
            ClipPath(
              clipper: TopCurveClipper(),
              child: Container(
                height: MediaQuery.of(context).size.height,
                color: const Color.fromARGB(35, 202, 202, 200),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: 120,
                left: 30,
                right: 30,
                bottom: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SignupOnboardingHeader(
                    title: "میزان آب",
                    stepLabel: "۱۲ از ۱۲",
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "میزان لیوان آب مصرفی روزانه خود را مشخص کنید.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Center(
                    child: SizedBox(
                      height: 200,
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 50,
                        diameterRatio: 1.5,
                        physics: const FixedExtentScrollPhysics(),
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedGlass = index + 1;
                          });
                        },
                        controller: _wheel,
                        childDelegate: ListWheelChildBuilderDelegate(
                          builder: (context, index) {
                            final isSelected = (index + 1) == selectedGlass;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF018A08)
                                      : const Color(0xFFE0E0E0),
                                  width: 2,
                                ),
                                color: isSelected
                                    ? const Color(0xFFE8F5E9)
                                    : Colors.transparent,
                              ),
                              child: Text(
                                toPersianNumber("${index + 1} لیوان"),
                                style: TextStyle(
                                  fontSize: isSelected ? 20 : 16,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? const Color(0xFF018A08)
                                      : const Color(0xFF232A34),
                                ),
                              ),
                            );
                          },
                          childCount: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Spacer(),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isSubmitting ? null : () async {
          try {
            setState(() {
              isSubmitting = true;
            });

            // Store water intake in UserData
            final userData = UserData.getInstance(widget.userId);
            userData.waterIntake = selectedGlass;
            
            // Submit using the service
            await WaterIntakeService.submitWaterIntake(
              userId: widget.userId,
              waterIntake: selectedGlass,
            );
            
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const HomePage(),
                ),
                (route) => false,
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(friendlyError(e)),
                  backgroundColor: Colors.red,
                ),
              );
              setState(() {
                isSubmitting = false;
              });
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSubmitting 
              ? const Color(0xFF9E9E9E) 
              : const Color(0xFF018A08),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: isSubmitting 
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.arrow_back_ios, color: Colors.white),
        label: const Text(
          "تایید و ادامه",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 100);
    path.quadraticBezierTo(size.width / 2, 50, size.width, 100);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
