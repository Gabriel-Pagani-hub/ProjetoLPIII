import 'package:flutter/material.dart';
import 'register.dart';
import 'login.dart';
import 'expensetracker.dart';
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      routes: {
        "/login": (context) => LoginPage(),
        "/register": (context) => RegisterPage(),
        "/expensetracker": (context) => ExpensetrackerPage(),
      },
      initialRoute: "/login",
    );
  }
}
