// import 'package:flutter/material.dart';
// import 'package:auth/custom_textfield.dart';
// import 'package:auth/screens/login_screen.dart';
// import 'package:auth/services/auth_services.dart';

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController nameController = TextEditingController();
//   final AuthService authService = AuthService();
//   void signupUser() async {
//     authService.signUpUser(
//       context: context,
//       email: emailController.text,
//       password: passwordController.text,
//       name: nameController.text,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Text("Signup", style: TextStyle(fontSize: 30)),
//           SizedBox(height: MediaQuery.of(context).size.height * 0.08),
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 20),
//             child: CustomTextField(
//               controller: nameController,
//               hintText: 'Enter your name',
//             ),
//           ),
//           const SizedBox(height: 20),
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 20),
//             child: CustomTextField(
//               controller: emailController,
//               hintText: 'Enter your email',
//             ),
//           ),
//           const SizedBox(height: 20),
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 20),
//             child: CustomTextField(
//               controller: passwordController,
//               hintText: 'Enter your password',
//             ),
//           ),
//           const SizedBox(height: 40),
//           ElevatedButton(
//             onPressed: signupUser,
//             style: ButtonStyle(
//               backgroundColor: WidgetStateProperty.resolveWith(
//                 (states) => Colors.blue,
//               ),
//               textStyle: WidgetStateProperty.resolveWith(
//                 (states) => const TextStyle(color: Colors.white, fontSize: 16),
//               ),
//               minimumSize: WidgetStateProperty.resolveWith(
//                 (states) => Size(MediaQuery.of(context).size.width / 2.5, 50),
//               ),
//             ),
//             child: const Text(
//               "Sign up",
//               style: TextStyle(color: Colors.white, fontSize: 16),
//             ),
//           ),
//           SizedBox(height: MediaQuery.of(context).size.height * 0.1),
//           TextButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginScreen()),
//               );
//             },
//             child: const Text('Login User?'),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:auth/custom_textfield.dart';
import 'package:auth/screens/login_screen.dart';
import 'package:auth/services/auth_services.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final AuthService authService = AuthService();

  Future<void> signupUser() async {
    debugPrint(
      "🔥 Signup button pressed",
    ); // <-- confirms button press in terminal
    await authService.signUpUser(
      context: context,
      email: emailController.text,
      password: passwordController.text,
      name: nameController.text,
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(title: Text("Signup")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Signup", style: TextStyle(fontSize: 30)),
              SizedBox(height: MediaQuery.of(context).size.height * 0.08),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomTextField(
                  controller: nameController,
                  hintText: 'Enter your name',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomTextField(
                  controller: emailController,
                  hintText: 'Enter your email',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomTextField(
                  controller: passwordController,
                  hintText: 'Enter your password',
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: signupUser,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => Colors.blue,
                  ),
                  textStyle: WidgetStateProperty.resolveWith(
                    (states) => const TextStyle(fontSize: 16),
                  ),
                  minimumSize: WidgetStateProperty.resolveWith(
                    (states) => Size(width / 2.5, 50),
                  ),
                ),
                child: const Text(
                  "Sign up",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Text('Login User?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
