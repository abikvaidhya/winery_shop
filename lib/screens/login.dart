import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/account.dart';
import 'package:winery_shop/misc/constants.dart';
import '../screens/home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  Account accounts = Get.find<Account>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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
              controller: accounts.userId.value,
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
                obscureText: accounts.obscure.value,
                controller: accounts.password.value,
                decoration: InputDecoration(
                  suffix: GestureDetector(
                    onTap: () => accounts.obscure(!accounts.obscure.value),
                    child: Icon(
                      accounts.obscure.value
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
            () => accounts.processing.value
                ? Center(child: CircularProgressIndicator())
                : Column(
                    spacing: 5,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          submitLogin();
                        },
                        child: Text('Login'),
                      ),
                    ],
                  ),
          ),

          Obx(
            () => Text(
              'App Version: ${accounts.myPackageData['version']}',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  submitLogin() async {
    await accounts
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
