import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/dealer_detail.dart';
import '../../models/dealer.dart' as model_dealer;

class DealerTile extends StatefulWidget {
  const DealerTile({super.key, required this.dealer});

  final model_dealer.Dealer dealer;

  @override
  State<DealerTile> createState() => _DealerTileState();
}

class _DealerTileState extends State<DealerTile> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Get.to(() => DealerDetail(dealer: widget.dealer)),
      title: SizedBox(
        height: 100,
        child: Center(
          child: Text(
            widget.dealer.name.capitalizeFirst!,
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      trailing: Text('${widget.dealer.stock}'),
    );
  }
}
