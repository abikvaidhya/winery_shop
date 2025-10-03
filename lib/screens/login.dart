import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/login.dart' as login_controller;

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  login_controller.Login loginController = Get.put(login_controller.Login());

  @override
  void dispose() {
    super.dispose();
    Get.delete<login_controller.Login>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          Image.asset('assets/images/logo.jpg', height: 200),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text('Login', style: TextStyle(fontSize: 18))],
          ),
          Container(
            width: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                width: 1,
                color: Colors.purple,
                style: BorderStyle.solid,
              ),
            ),
            child: TextField(
              controller: loginController.userId.value,
              decoration: const InputDecoration(
                hintText: 'username',
                contentPadding: EdgeInsets.all(15),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                // Do something
              },
            ),
          ),

          Container(
            width: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                width: 1,
                color: Colors.purple,
                style: BorderStyle.solid,
              ),
            ),
            child: TextField(
              obscureText: true,
              controller: loginController.password.value,
              decoration: const InputDecoration(
                hintText: 'password',
                contentPadding: EdgeInsets.all(15),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                // Do something
              },
            ),
          ),

          Column(
            spacing: 5,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(
                    () => Checkbox(
                      value: loginController.rememberLogin.value,
                      onChanged: (value) =>
                          loginController.rememberLogin(value),
                    ),
                  ),
                  Text('Save credentials'),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  loginController.login();
                },
                child: Text('Login'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
