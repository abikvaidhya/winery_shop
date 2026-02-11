import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/loyalty.dart' as controller_loyalty;
import '../screens/loyalty.dart';

class LoyaltyManagement extends StatefulWidget {
  const LoyaltyManagement({super.key});

  @override
  State<LoyaltyManagement> createState() => _LoyaltyManagementState();
}

class _LoyaltyManagementState extends State<LoyaltyManagement> {
  controller_loyalty.Loyalty loyalty = Get.put(controller_loyalty.Loyalty());

  @override
  void dispose() {
    super.dispose();
    Get.delete<controller_loyalty.Loyalty>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Loyalty Management"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.to(() => Loyalty())!.whenComplete(() {
              loyalty.getAllLoyalties();
            }),
            icon: Icon(Icons.add),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          children: [
            Obx(
              () => (loyalty.loading.value)
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: loyalty.allLoyalties.length,
                      shrinkWrap: true,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          onTap: () => Get.to(
                            () =>
                                Loyalty(customer: loyalty.allLoyalties[index]),
                          )!.whenComplete(() => loyalty.getAllLoyalties()),
                          title: Text(loyalty.allLoyalties[index].name),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
