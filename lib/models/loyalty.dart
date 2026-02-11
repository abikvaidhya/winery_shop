import '../misc/time_conversion.dart';

Loyalty getLoyaltyFromJson(Map<String, dynamic> str) => Loyalty.fromJson(str);

Map<String, dynamic> loyaltyToJson(Loyalty data) => data.toJson();

class Loyalty {
  int id = 0, totalClaims = 0;
  String name = '', phone = '';
  double points = 0.0;
  DateTime created = DateTime.now(), lastClaimed = DateTime.now();
  var lastClaimedBy = '';

  Loyalty({
    required this.id,
    required this.name,
    required this.phone,
    required this.points,
    required this.created,
    required this.lastClaimed,
    required this.lastClaimedBy,
    required this.totalClaims,
  });

  Loyalty.fromJson(Map<String, dynamic> json) {
    // id = json['id'];
    name = json['name'] ?? 'n/a';
    phone = json['phone'] ?? 'n/a';
    points = double.parse((json['points'] ?? 0).toString());
    created = DateTime.parse(utcToNepaliString(json['created_at']));
    lastClaimed = DateTime.parse(
      utcToNepaliString(json['last_claimed'] ?? json['created_at']),
    );
    lastClaimedBy = json['last_claimed_by'];
    totalClaims = json['total_claims'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final cart = <String, dynamic>{};
    // cart['id'] = id;
    cart['name'] = name;
    cart['phone'] = phone;
    cart['points'] = points;
    // cart['created'] = created.toString();
    // cart['last_claimed'] = lastClaimed;
    // cart['last_claimed_by'] = lastClaimedBy.toString();
    cart['total_claims'] = totalClaims;
    return cart;
  }
}
