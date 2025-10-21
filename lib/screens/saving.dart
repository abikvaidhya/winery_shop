import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/saving.dart' as controller_saving;

class Saving extends StatefulWidget {
  const Saving({super.key});

  @override
  State<Saving> createState() => _SavingState();
}

class _SavingState extends State<Saving> {
  final _formKey = GlobalKey<FormState>();
  controller_saving.Saving saving = Get.put(controller_saving.Saving());

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<controller_saving.Saving>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Saving/Deposit'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Form(
          key: _formKey,
          child: Center(
            child: Column(
              spacing: 20,
              // mainAxisAlignment: MainAxisAlignment.center,
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                      controller: saving.amount.value,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                        signed: false,
                      ),
                      decoration: InputDecoration(
                        hintText: '500',
                        contentPadding: EdgeInsets.all(15),
                        border: InputBorder.none,
                      ),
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
                      controller: saving.to.value,
                      decoration: InputDecoration(
                        hintText: 'jay manakamana',
                        contentPadding: EdgeInsets.all(15),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (value) => submitDepositSlip(),
                    ),
                  ),
                ),

                Obx(
                  () => (saving.processing.value)
                      ? Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: submitDepositSlip,
                          child: Text('Deposit'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  submitDepositSlip() async {
    if (_formKey.currentState!.validate()) {
      await saving
          .depositMoney()
          .then((v) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('Deposit successful!')),
            );
            Get.back();
          })
          .catchError((e) {
            debugPrint('>> error with deposit: ${e.toString()}');
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
          });
    }
  }
}
