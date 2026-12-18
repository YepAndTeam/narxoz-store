import 'product.dart';

class CartItem {
  final Product product;
  final int quantity;
  final String selectedSize;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize = 'One Size',
  });

  double get subtotal => product.price * quantity;

  String get lineKey => '${product.id}_$selectedSize';

  CartItem copyWith({
    Product? product,
    int? quantity,
    String? selectedSize,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = Product.fromJson(json['product'] as Map<String, dynamic>);
    return CartItem(
      product: product,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      selectedSize:
          (json['selectedSize'] as String?) ??
          (product.sizes.isNotEmpty ? product.sizes.first : 'One Size'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'selectedSize': selectedSize,
    };
  }
}
