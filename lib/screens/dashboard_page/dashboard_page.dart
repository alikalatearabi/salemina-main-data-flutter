import 'package:flutter/material.dart';
import 'package:main_app/screens/dashboard_page/weekly_content.dart';
import 'package:main_app/screens/dashboard_page/yearly_content.dart';

import 'daily_content.dart';
import 'monthly_content.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:  const Align(
          alignment: Alignment.centerRight,
          child: Text('داشبورد',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        ),
      toolbarHeight: MediaQuery.of(context).size.height * 0.08,
      ),
      body: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width*0.87692307692307692307692307692308,
            height: MediaQuery.of(context).size.height*0.05089058524173027989821882951654,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _buildTabButton('روزانه', 0),
                _buildTabButton('هفتگی', 1),
                _buildTabButton('ماهانه', 2),
                _buildTabButton('سالانه', 3),
              ],
            ),
          ),
            Expanded(
              child: Align(
                alignment: Alignment.center,
                child: _getContentForSelectedIndex(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getContentForSelectedIndex() {
    switch (_selectedIndex) {
      case 0:
        return  DailyContent();
      case 1:
        return  WeeklyContent();
      case 2:
        return  MonthlyContent();
      case 3:
        return  YearlyContent();
      default:
        return  DailyContent();
    }
  }

  Widget _buildTabButton(String text, int index) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (_selectedIndex == index) return;
            setState(() {
              _selectedIndex = index;
            });
          },
          child: Container(
            alignment: Alignment.center,
            height: MediaQuery.of(context).size.height * 0.04,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFF232A34) : const Color(0xFF647482),
              ),
            ),
          ),
        ),
      ),
    );
  }

}
