import 'package:bengkel_1/view/auth/login_page.dart';
import 'package:bengkel_1/view/auth/register_page.dart';
import 'package:bengkel_1/view/splash_screen.dart';
import 'package:bengkel_1/view/user/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  initializeDateFormatting("id_ID");
  runApp(const BengkelKu());
}

class BengkelKu extends StatelessWidget {
  const BengkelKu({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MotoCare',
      theme: ThemeData(
        datePickerTheme: DatePickerThemeData(
          backgroundColor: Colors.blue.shade100,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightGreen),
        useMaterial3: true,
      ),
      initialRoute: SplashScreen.id,
      routes: {
        SplashScreen.id: (context) => const SplashScreen(),
        LoginPage.id: (context) => const LoginPage(),
        RegisterPage.id: (context) => const RegisterPage(),
        DashboardScreen.id: (context) => const DashboardScreen(),
        // ProfilePage.id: (context) => const ProfilePage(),
        // BuatServisPage.id: (context) => const BuatServisPage(),
        // RiwayatServisPage.id: (context) => const RiwayatServisPage(),
        // AddServisPage.id: (context) => const AddServicePage(),
        // StatusServisPage.id: (context) => const StatusServisPage(),
      },
      // home: LoginPage(),
      // home: DashboardScreen(),
      // home: AddServicePage(),
      // home: HistoryPage(historyList: []),
    );
  }
}
