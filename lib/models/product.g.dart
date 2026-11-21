// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as int,
      qty: fields[4] as int,
      unitConversion: fields[5] as int,
      stock: fields[6] as int,
      name: fields[1] as String,
      dealer: fields[7] as String,
      category: fields[8] as String,
      retailPrice: fields[2] as double,
      mrp: fields[3] as double,
      barcode: fields[12] as String,
      unit: fields[10] as String,
      unitAmount: fields[11] as double,
      includeVat: fields[13] as bool,
    )..restocked = fields[9] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.retailPrice)
      ..writeByte(3)
      ..write(obj.mrp)
      ..writeByte(4)
      ..write(obj.qty)
      ..writeByte(5)
      ..write(obj.unitConversion)
      ..writeByte(6)
      ..write(obj.stock)
      ..writeByte(7)
      ..write(obj.dealer)
      ..writeByte(8)
      ..write(obj.category)
      ..writeByte(9)
      ..write(obj.restocked)
      ..writeByte(10)
      ..write(obj.unit)
      ..writeByte(11)
      ..write(obj.unitAmount)
      ..writeByte(12)
      ..write(obj.barcode)
      ..writeByte(13)
      ..write(obj.includeVat);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
