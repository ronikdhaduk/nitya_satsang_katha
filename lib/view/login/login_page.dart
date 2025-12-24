import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/component/custom_text.dart';
import 'package:nitya_satsang_katha/view/login/request_for_login.dart';
import 'package:nitya_satsang_katha/view_model/login_view_model/login_page_view_model.dart';
import 'package:provider/provider.dart';

import '../../component/submit_btn.dart';
import '../../utils/app_color_const.dart';
import '../../utils/utils.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = Provider.of<LoginPageViewModel>(context);
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(height: size.height * 0.05, width: double.infinity, color: AppColorConst.primaryColor),
                SizedBox(height: 4),
                Container(height: 3, width: double.infinity, color: AppColorConst.primaryColor),
              ],
            ),
          ),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + 16,
                16,
                16,
              ).copyWith(
                bottom: size.height * 0.005 + 24 + keyboardHeight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: size.height * 0.01),
                  Image.asset("assets/images/login_01.png", height: size.height * 0.025),
                  SizedBox(height: size.height * 0.03),
                  Image.asset("assets/images/login_02.png", height: size.height * 0.13),
                  SizedBox(height: size.height * 0.03),
                  Image.asset("assets/images/login_03.png", height: size.height * 0.04,),
                  SizedBox(height: size.height * 0.03),

                  // Email
                  Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.1),
                    child: TextFormField(
                      controller: emailController,
                      cursorColor: AppColorConst.primaryColor,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }

                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );

                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Enter a valid email address';
                        }

                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: "Email ID",
                        filled: true,
                        fillColor: AppColorConst.textFieldFillColor,
                        isDense: false,
                        contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                        prefixIcon: SizedBox(
                          width: 55,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(Icons.email, color: AppColorConst.primaryColor),
                              Container(
                                width: 1.5,
                                height: 50,
                                color: AppColorConst.primaryColor,
                              ),
                            ],
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColorConst.primaryColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColorConst.primaryColor),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Password
                  Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.1),
                    child: TextFormField(
                      controller: passwordController,
                      obscureText: provider.isHidePassword,
                      cursorColor: AppColorConst.primaryColor,
                      decoration: InputDecoration(
                        hintText: "Password",
                        filled: true,
                        fillColor: AppColorConst.textFieldFillColor,
                        prefixIcon: SizedBox(
                          width: 55,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(Icons.lock, color: AppColorConst.primaryColor),
                              Container(
                                width: 1.5,
                                height: 50,
                                color: AppColorConst.primaryColor,
                              ),
                            ],
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            provider.isHidePassword ? Icons.visibility_off : Icons.visibility,
                            color: AppColorConst.primaryColor,
                          ),
                          onPressed: provider.showHidePassword,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColorConst.primaryColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColorConst.primaryColor),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),

                  // Submit button and any other widgets
                  Consumer<LoginPageViewModel>(
                    builder: (context, provider, child) {
                      return Container(
                        alignment: Alignment.center,
                        // padding: EdgeInsets.symmetric(horizontal: size.width * 0.1),
                        child: SubmitBtn(
                          isLoading: provider.isLoading,
                          btnName: "Login",
                          onPress: () {
                            log("emailController=> ${emailController.text.trim()}");
                            log("passwordController=> ${passwordController.text.trim()}");
                            if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                              provider.loginApi(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                context: context,
                              );
                            } else {
                              Utils.showToastSuccessMessage("Please required field enter", context);
                            }
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: size.height * 0.015),
                  MyText(
                    text: "Or",
                    textAlign: TextAlign.center,
                    textStyle: TextStyle(fontSize: 20, color: AppColorConst.primaryColor, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: size.height * 0.015),
                  Container(
                    alignment: Alignment.center,
                    child: SubmitBtn(
                      btnName: "Send Login Request",
                      backgroundColor: AppColorConst.secondaryColor1,
                      onPress: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => RequestForLogin()));
                      },
                    ),
                  ),
                  //Extra spacer so content has breathing room
                  // SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // BOTTOM fixed images
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  "assets/images/login_04.png",
                  height: size.height * 0.04,
                  width: size.width * 0.8,
                  fit: BoxFit.contain,
                ),
                SizedBox(
                  height: size.height * 0.05,
                ),
                Image.asset(
                  "assets/images/login_05.png",
                  height: size.height * 0.15,
                  width: size.width,
                  fit: BoxFit.fill,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    emailController.clear();
    passwordController.clear();
  }
}
