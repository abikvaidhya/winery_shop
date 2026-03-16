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
    return Center(
      child: Form(
        key: _formKey,
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          margin: EdgeInsets.all(10),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              spacing: 20,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAVINGS',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                ),

                // amount
                Container(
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
                        labelText: 'Amount',
                        hintText: '500',
                        contentPadding: EdgeInsets.all(15),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),

                // savings to
                Container(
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
                        labelText: 'Deposit',
                        hintText: 'jay manakamana',
                        contentPadding: EdgeInsets.all(15),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (value) => submitDepositSlip(),
                    ),
                  ),
                ),

                Center(
                  child: Obx(
                    () => (saving.processing.value)
                        ? CircularProgressIndicator()
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 30,
                              ),
                            ),
                            onPressed: submitDepositSlip,
                            child: Text(
                              'Deposit',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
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
