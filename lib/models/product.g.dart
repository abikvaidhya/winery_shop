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
      qty: fields[1] as int,
      stock: fields[2] as int,
      name: fields[3] as String,
      dealer: fields[4] as String,
      category: fields[5] as String,
      retailPrice: fields[6] as double,
      mrp: fields[7] as double,
      includeVat: fields[9] as bool,
    )..restocked = fields[8] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.qty)
      ..writeByte(2)
      ..write(obj.stock)
      ..writeByte(3)
      ..write(obj.name)
      ..writeByte(4)
      ..write(obj.dealer)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.retailPrice)
      ..writeByte(7)
      ..write(obj.mrp)
      ..writeByte(8)
      ..write(obj.restocked)
      ..writeByte(9)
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
