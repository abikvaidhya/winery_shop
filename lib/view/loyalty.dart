import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/loyalty.dart' as controller_loyalty;
import '../models/loyalty.dart' as model_loyalty;

class Loyalty extends StatelessWidget {
  Loyalty({super.key, this.customer});

  final model_loyalty.Loyalty? customer;

  final controller_loyalty.Loyalty loyalty = Get.find<controller_loyalty.Loyalty>();

  @override
  Widget build(BuildContext context) {
    if (customer != null) {
      loyalty.name.value.text = customer!.name;
      loyalty.phone.value.text = customer!.phone;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          customer != null ? 'Update Customer' : 'Add New Customer',
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 15),
        child: Form(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 20,
              children: [
                // customer name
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
                    controller: loyalty.name.value,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Customer name',
                      hintText: 'Brijesh Thapa',
                      hintStyle: TextStyle(fontStyle: FontStyle.italic),
                      contentPadding: EdgeInsets.all(15),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                // customer phone number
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
                    controller: loyalty.phone.value,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Contact number',
                      hintText: '9815102692',
                      hintStyle: TextStyle(fontStyle: FontStyle.italic),
                      contentPadding: EdgeInsets.all(15),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                // buttons
                Obx(
                  () => (loyalty.processing.value)
                      ? Center(child: CircularProgressIndicator())
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 20,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                loyalty.name.value.clear();
                                loyalty.phone.value.clear();
                                Get.back();
                              },
                              child: Text(
                                'Cancel',
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                await loyalty
                                    .addCustomer(
                                      update: customer != null,
                                      customer: customer,
                                    )
                                    .then((response) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            (customer != null)
                                                ? 'Customer detail updated!'
                                                : 'Yay! Loyalty added!',
                                          ),
                                        ),
                                      );
                                      Get.back();
                                    })
                                    .catchError((e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error! ${e.toString()}',
                                          ),
                                        ),
                                      );
                                    });
                              },
                              child: Text(
                                (customer == null) ? 'Add' : 'Update',
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
