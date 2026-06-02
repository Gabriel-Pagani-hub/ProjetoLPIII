import 'package:expense_tracker/login.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

TextEditingController txtName = TextEditingController();
TextEditingController txtEmail = TextEditingController();
TextEditingController txtPassword = TextEditingController();
TextEditingController txtConfirmPassword = TextEditingController();

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(

          constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height,
            ),
            
          padding: const EdgeInsets.all(16),

          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFEFF6FF),
                Color(0xFFE0E7FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),

              child: Card(
                elevation: 4,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      // ===== ICON =====

                      Container(
                        height: 48,
                        width: 48,

                        decoration: const BoxDecoration(
                          color: Colors.indigo,
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.attach_money,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ===== TITLE =====

                      const Text(
                        "Create Account",

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        "Sign up to start tracking your expenses",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ===== FULL NAME =====

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Text("Full Name"),

                          const SizedBox(height: 4),

                          TextField(
                            controller: txtName,

                            decoration: InputDecoration(
                              hintText: "John Doe",

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),

                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // ===== EMAIL =====

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Text("Email"),

                          const SizedBox(height: 4),

                          TextField(
                            controller: txtEmail,

                            decoration: InputDecoration(
                              hintText: "you@example.com",

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),

                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // ===== PASSWORD =====

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Text("Password"),

                          const SizedBox(height: 4),

                          TextField(
                            controller: txtPassword,
                            obscureText: true,

                            decoration: InputDecoration(
                              hintText: "••••••••",

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),

                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // ===== CONFIRM PASSWORD =====

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Text("Confirm Password"),

                          const SizedBox(height: 4),

                          TextField(
                            controller:
                                txtConfirmPassword,
                            obscureText: true,

                            decoration: InputDecoration(
                              hintText: "••••••••",

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),

                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ===== SIGN UP BUTTON =====

                      SizedBox(
                        width: double.infinity,

                        child: ElevatedButton(
                          onPressed: () async {
                            // PASSWORD VALIDATION

                            if (txtPassword.text.trim() !=
                                txtConfirmPassword.text
                                    .trim()) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Passwords do not match",
                                  ),

                                  backgroundColor:
                                      Colors.red,
                                ),
                              );

                              return;
                            }

                            try {
                              var credential =
                                  await FirebaseAuth
                                      .instance
                                      .createUserWithEmailAndPassword(
                                email: txtEmail.text
                                    .trim(),

                                password:
                                    txtPassword.text
                                        .trim(),
                              );

                              await credential.user
                                  ?.updateDisplayName(
                                txtName.text,
                              );

                              Navigator
                                  .pushReplacementNamed(
                                context,
                                "/expensetracker",
                              );
                            } on FirebaseAuthException catch (ex) {
                              final snackBar =
                                  SnackBar(
                                content:
                                    Text(ex.message!),

                                backgroundColor:
                                    Colors.red,

                                behavior:
                                    SnackBarBehavior
                                        .floating,

                                duration:
                                    const Duration(
                                  seconds: 2,
                                ),
                              );

                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(
                                snackBar,
                              );
                            }
                          },

                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.black,

                            foregroundColor:
                                Colors.white,

                            padding:
                                const EdgeInsets
                                    .symmetric(
                              vertical: 14,
                            ),
                          ),

                          child:
                              const Text("Sign Up"),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ===== LOGIN LINK =====

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [
                          const Text(
                            "Already have an account? ",
                          ),

                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (context) =>
                                      LoginPage(),
                                ),
                              );
                            },

                            child: const Text(
                              "Sign in",

                              style: TextStyle(
                                color: Colors.indigo,
                                decoration:
                                    TextDecoration
                                        .underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}