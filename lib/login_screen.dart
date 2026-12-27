import 'package:flutter/material.dart';
import 'package:to_do_app/custom_button.dart';
import 'package:to_do_app/custom_text_form_field.dart';
import 'package:to_do_app/home_page.dart';
// import 'package:to_do_app/second_screen.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF9F9F9),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Color(0xffF9F9F9),
        title: Text(
          'Login',
          style: TextStyle(
            fontSize: 34,
            fontWeight: .w700,
            color: Color(0xff222222),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(height: 20),
            Form(
              key: formKey,
              child: Column(
                children: [
                  CustomTextFormField(
                    controller: emailController,
                    label: 'Email',
                    hintText: 'noor@gmail.com',
                    keyboardType: .emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email cannot be empty';
                      }
                      RegExp emailRegex = RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      );
                      if (!emailRegex.hasMatch(value)) {
                        return 'enter valid email';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 20),

                  CustomTextFormField(
                    controller: passwordController,
                    label: 'PassWord',
                    hintText: 'Enter your password',
                    keyboardType: .visiblePassword,
                    ispassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'password cannot be empty';
                      }
                      RegExp passwordRegex = RegExp(
                        r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$',
                      );
                      if (!passwordRegex.hasMatch(value)) {
                        return 'Password must be at least 8 characters and contain letters and numbers';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: .end,
              children: [
                Text(
                  'Forgot your password?',
                  style: TextStyle(fontSize: 14, color: Color(0xff222222)),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.arrow_forward,
                    color: Color.fromARGB(255, 255, 172, 7),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
            CustomButton(
              text: 'Login',
              backgroundColor: const Color.fromARGB(255, 255, 172, 7),
              onTap: () {
                if (formKey.currentState!.validate()) {
                  // ignore: avoid_print
                  print('login success');

                  final snackBar = SnackBar(
                    elevation: 0,
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.transparent,
                    content: AwesomeSnackbarContent(
                      title: 'Success!',
                      message: 'You have successfully logged in!',
                      contentType: ContentType.success,
                    ),
                  );

                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(snackBar);

                  Future.delayed(Duration(seconds: 2), () {
                    Navigator.push(
                      // ignore: use_build_context_synchronously
                      context,
                      MaterialPageRoute(builder: (context) => HomeScreen()),
                    );
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
