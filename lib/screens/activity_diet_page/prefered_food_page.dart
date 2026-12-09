import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:main_app/screens/activity_diet_page/allergies_page.dart';
import 'package:main_app/models/user_data.dart';
import 'package:main_app/services/food_preference_service.dart';
import 'package:main_app/widgets/signup_back_button.dart';

class PreferredFoodPage extends StatefulWidget {
  final int userId;
  
  const PreferredFoodPage({super.key, required this.userId});

  @override
  PreferredFoodPageState createState() => PreferredFoodPageState();
}

class PreferredFoodPageState extends State<PreferredFoodPage> {
  String? selectedPreference;
  List<FoodPreference> preferences = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchFoodPreferences();
  }

  Future<void> fetchFoodPreferences() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final fetchedPreferences = await FoodPreferenceService.getFoodPreferences();
      
      setState(() {
        preferences = fetchedPreferences;
        final saved = UserData.getInstance(widget.userId).dietType;
        if (fetchedPreferences.any((f) => f.title == saved)) selectedPreference = saved;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = friendlyError(e);
      });
    }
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
                    title: "ترجیحات غذایی",
                    stepLabel: "۱۰ از ۱۲",
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "ترجیح برنامه غذایی خود را انتخاب کنید.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : errorMessage != null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      friendlyError(errorMessage!),
                                      style: const TextStyle(color: Colors.red),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: fetchFoodPreferences,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF018A08),
                                      ),
                                      child: const Text(
                                        "تلاش مجدد",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: preferences.length,
                                itemBuilder: (context, index) {
                                  final preference = preferences[index];
                                  return _buildPreferenceOption(preference);
                                },
                              ),
                  ),
                  const SizedBox(height: 16),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferenceOption(FoodPreference preference) {
    final isSelected = selectedPreference == preference.title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPreference = isSelected ? null : preference.title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF018A08)
                : const Color.fromARGB(255, 197, 203, 209),
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preference.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: isSelected
                            ? const Color(0xFF018A08)
                            : const Color(0xFF232A34),
                      ),
                    ),
                    if (RegExp(r'[\u0600-\u06FF]').hasMatch(preference.description)) ...[
                      const SizedBox(height: 8),
                      Text(
                        preference.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected ? const Color(0xFF018A08) : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final isEnabled = selectedPreference != null;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isEnabled
            ? () async {
                try {
                  final userData = UserData.getInstance(widget.userId);
                  userData.dietType = selectedPreference!;

                  // Get the selected preference object
                  final prefObj = preferences.firstWhere((p) => p.title == selectedPreference);

                  // Submit using the service
                  await FoodPreferenceService.submitDietaryPreferences(
                    userId: widget.userId,
                    appetiteMode: userData.appetiteLevel!,
                    foodPreferences: [{'id': prefObj.id}],
                  );

                  if (mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AllergiesPage(userId: widget.userId),
                      ),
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
                  }
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isEnabled ? const Color(0xFF018A08) : const Color(0xFF9E9E9E),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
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
    path.lineTo(0, 80);
    path.quadraticBezierTo(size.width / 2, 50, size.width, 80);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
