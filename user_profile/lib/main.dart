import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

// Color Theme (clean & consistent)
class AppColors {
  static const primary = Color(0xFF839958);
  static const secondary = Color(0xFF0A3323);
  static const background = Color(0xFFF7F4D5);
  static const white = Color(0xFFD3968C);
}

// Root App
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'User Profile',
      home: ProfileScreen(),
    );
  }
}

// Profile Screen
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: Text("User Profile"),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Image + Icon fallback
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary,
              ),
              child: ClipOval(
                child: Image.network(
                  "https://i.pravatar.cc/300",
                  fit: BoxFit.cover,

                  // If image fails → show icon
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.person, size: 60, color: Colors.white);
                  },
                ),
              ),
            ),

            SizedBox(height: 16),

            // Name
            Text(
              "Neha Shekhawat",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),

            SizedBox(height: 8),

            // Bio
            Text(
              "Flutter Developer | Tech Enthusiast | Learning everyday ",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),

            SizedBox(height: 20),

            // Details Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Details",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade300,
                    ),
                  ),

                  SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(Icons.email, color: Colors.grey.shade700),
                      SizedBox(width: 10),
                      Text("nehashekhawat216@gmail.com"),
                    ],
                  ),

                  SizedBox(height: 10),

                  Row(
                    children: [
                      Icon(Icons.phone, color: Colors.grey.shade700),
                      SizedBox(width: 10),
                      Text("+91 9876543210"),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),

            // Follow Button
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Follow",
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
