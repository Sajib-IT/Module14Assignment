class ProductModel {
  final String? id;
  final String? productName;
  final dynamic productCode;
  final String? img;
  final int? qty;
  final int? unitPrice;
  final int? totalPrice;

  ProductModel({
    this.id,
    this.productName,
    this.productCode,
    this.img,
    this.qty,
    this.unitPrice,
    this.totalPrice,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id']?.toString(),
      productName: json['ProductName']?.toString(),
      productCode: json['ProductCode'],
      img: json['Img']?.toString(),
      qty: json['Qty'] is int ? json['Qty'] : (json['Qty'] != null ? int.tryParse(json['Qty'].toString()) : null),
      unitPrice: json['UnitPrice'] is int ? json['UnitPrice'] : (json['UnitPrice'] != null ? int.tryParse(json['UnitPrice'].toString()) : null),
      totalPrice: json['TotalPrice'] is int ? json['TotalPrice'] : (json['TotalPrice'] != null ? int.tryParse(json['TotalPrice'].toString()) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ProductName": productName,
      "ProductCode": productCode,
      "Img": img,
      "Qty": qty,
      "UnitPrice": unitPrice,
      "TotalPrice": totalPrice,
    };
  }
}
