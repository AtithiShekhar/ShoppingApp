import 'cart_item.dart';

class UserDetails {
  String name;
  String email;
  String phone;

  UserDetails({
    this.name = '',
    this.email = '',
    this.phone = '',
  });

  bool get isValid {
    return name.isNotEmpty &&
        email.isNotEmpty &&
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email) &&
        phone.length >= 10;
  }
}

class ShippingAddress {
  String addressLine;
  String city;
  String state;
  String pincode;

  ShippingAddress({
    this.addressLine = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
  });

  bool get isValid {
    return addressLine.isNotEmpty &&
        city.isNotEmpty &&
        state.isNotEmpty &&
        pincode.length >= 5;
  }

  String get fullAddress => '$addressLine, $city, $state - $pincode';
}

class PaymentDetails {
  String method;

  PaymentDetails({
    this.method = '',
  });

  bool get isValid => method.isNotEmpty;
}

class Order {
  final String orderId;
  final List<CartItem> items;
  final UserDetails userDetails;
  final ShippingAddress shippingAddress;
  final PaymentDetails paymentDetails;
  final double totalAmount;
  final DateTime orderDate;

  Order({
    required this.orderId,
    required this.items,
    required this.userDetails,
    required this.shippingAddress,
    required this.paymentDetails,
    required this.totalAmount,
    required this.orderDate,
  });
}
