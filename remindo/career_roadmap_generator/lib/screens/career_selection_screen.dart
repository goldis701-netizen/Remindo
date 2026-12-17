import 'package:flutter/material.dart';
import 'roadmap_screen.dart';

class CareerSelectionScreen extends StatefulWidget {
  const CareerSelectionScreen({super.key});

  @override
  State<CareerSelectionScreen> createState() =>
      _CareerSelectionScreenState();
}

class _CareerSelectionScreenState
    extends State<CareerSelectionScreen> {

  String? selectedCareer;

  final List<Map<String, dynamic>> careers = [
    {
      "name": "Flutter Developer",
      "icon": Icons.phone_android,
      "color": Colors.blue,
      "salary": "₹5 - ₹12 LPA",
      "duration": "6 - 8 Months",
      "level": "Intermediate",
    },
    {
      "name": "Full Stack Developer",
      "icon": Icons.language,
      "color": Colors.purple,
      "salary": "₹6 - ₹15 LPA",
      "duration": "8 - 12 Months",
      "level": "Advanced",
    },
    {
      "name": "AI Engineer",
      "icon": Icons.smart_toy,
      "color": Colors.green,
      "salary": "₹8 - ₹20 LPA",
      "duration": "10 - 14 Months",
      "level": "Advanced",
    },
    {
      "name": "Data Scientist",
      "icon": Icons.analytics,
      "color": Colors.orange,
      "salary": "₹7 - ₹18 LPA",
      "duration": "10 - 14 Months",
      "level": "Advanced",
    },
    {
      "name": "Cyber Security",
      "icon": Icons.security,
      "color": Colors.red,
      "salary": "₹6 - ₹16 LPA",
      "duration": "8 - 12 Months",
      "level": "Advanced",
    },
    {
      "name": "UI/UX Designer",
      "icon": Icons.design_services,
      "color": Colors.pink,
      "salary": "₹4 - ₹10 LPA",
      "duration": "5 - 7 Months",
      "level": "Beginner",
    },
  ];

  void continueToRoadmap() {
    if (selectedCareer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a career first"),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoadmapScreen(
          career: selectedCareer!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        title: const Text("Choose Your Career"),
        centerTitle: true,
      ),

      body: Column(
        children: [

          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF4F46E5),
                  Color(0xFF7C3AED),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),

            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  "What do you want to become?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  "Select a career and we'll create a personalized roadmap for you.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          // Career Cards
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: careers.length,

              itemBuilder: (context, index) {

                final career = careers[index];

                final isSelected =
                    selectedCareer == career["name"];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCareer = career["name"];
                    });
                  },

                  child: AnimatedContainer(
                    duration:
                        const Duration(milliseconds: 250),

                    margin:
                        const EdgeInsets.only(bottom: 14),

                    padding:
                        const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(18),

                      border: Border.all(
                        color: isSelected
                            ? career["color"]
                            : Colors.transparent,

                        width: 2,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [

                        Container(
                          height: 55,
                          width: 55,

                          decoration: BoxDecoration(
                            color: career["color"].withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),

                          child: Icon(
                            career["icon"],
                            color: career["color"],
                            size: 30,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              Text(
                                career["name"],
                                style:
                                    const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                "${career["salary"]} • ${career["duration"]}",
                                style:
                                    const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                "Level: ${career["level"]}",
                                style:
                                    TextStyle(
                                  color:
                                      career["color"],
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        AnimatedSwitcher(
                          duration:
                              const Duration(
                            milliseconds: 200,
                          ),

                          child: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  key: const ValueKey(
                                      "selected"),
                                  color:
                                      career["color"],
                                  size: 30,
                                )
                              : const Icon(
                                  Icons
                                      .radio_button_unchecked,
                                  key: ValueKey(
                                      "unselected"),
                                  color: Colors.grey,
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Continue Button
          Padding(
            padding: const EdgeInsets.all(16),

            child: SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: continueToRoadmap,

                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF4F46E5),

                  foregroundColor:
                      Colors.white,

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),

                child: Text(
                  selectedCareer == null
                      ? "Select Career"
                      : "Create My Roadmap →",

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}