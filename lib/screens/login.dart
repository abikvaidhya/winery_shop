import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:winery_shop/misc/constants.dart';
import '../controllers/login.dart' as login_controller;
import '../screens/home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  login_controller.Login login = Get.put(login_controller.Login());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    login.getVersion();
  }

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
        spacing: 10,
        children: [
          Image.asset(logoNoBg, height: 250),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text('Login', style: TextStyle(fontSize: 16))],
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
              controller: login.userId.value,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'username',
                contentPadding: EdgeInsets.all(15),
                border: InputBorder.none,
              ),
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
            child: Obx(
              () => TextField(
                keyboardType: TextInputType.visiblePassword,
                obscureText: login.obscure.value,
                controller: login.password.value,
                decoration: InputDecoration(
                  suffix: GestureDetector(
                    onTap: () => login.obscure(!login.obscure.value),
                    child: Icon(
                      login.obscure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 16,
                    ),
                  ),
                  hintText: 'password',
                  contentPadding: EdgeInsets.all(15),
                  border: InputBorder.none,
                ),
                onSubmitted: (value) => submitLogin(),
              ),
            ),
          ),

          Obx(
            () => login.processing.value
                ? Center(child: CircularProgressIndicator())
                : Column(
                    spacing: 5,
                    children: [
                      (UniversalPlatform.isWeb ||
                              UniversalPlatform.isDesktopOrWeb)
                          ? SizedBox.shrink()
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Obx(
                                  () => Checkbox(
                                    value: login.rememberLogin.value,
                                    onChanged: (value) =>
                                        login.rememberLogin(value),
                                  ),
                                ),
                                Text('Save credentials'),
                              ],
                            ),
                      ElevatedButton(
                        onPressed: () {
                          submitLogin();
                        },
                        child: Text('Login'),
                      ),
                    ],
                  ),
          ),

          Text(
            'App Version: ${login.myPackageData['version']}',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  submitLogin() async {
    await login
        .login()
        .then((e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('Yay! Login success!')),
            );
          }
          Get.offAll(() => Home());
        })
        .catchError((e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
        });
  }
}
