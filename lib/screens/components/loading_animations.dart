import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReportHeaderTileShimmer extends StatelessWidget {
  const ReportHeaderTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        // margin: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.shade900,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        height: 100,
        width: 200,
      ),
    );
  }
}

class ReportChipsShimmer extends StatelessWidget {
  const ReportChipsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.green.shade900,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        height: 40,
        width: 150,
      ),
    );
  }
}

class ListTileShimmer extends StatelessWidget {
  const ListTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.shade900,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        height: 120,
      ),
    );
  }
}

class TileShimmer extends StatelessWidget {
  const TileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.green.shade900,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        height: 100,
        width: 200,
      ),
    );
  }
}
