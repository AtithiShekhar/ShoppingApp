import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class CheckoutProvider with ChangeNotifier {
  int _currentStep = 0;
  final UserDetails _userDetails = UserDetails();
  final ShippingAddress _shippingAddress = ShippingAddress();
  final PaymentDetails _paymentDetails = PaymentDetails();
  Order? _lastOrder;

  int get currentStep => _currentStep;
  UserDetails get userDetails => _userDetails;
  ShippingAddress get shippingAddress => _shippingAddress;
  PaymentDetails get paymentDetails => _paymentDetails;
  Order? get lastOrder => _lastOrder;

  bool get canProceedFromStep1 => _userDetails.isValid;
  bool get canProceedFromStep2 => _shippingAddress.isValid;
  bool get canPlaceOrder => _paymentDetails.isValid;

  void setCurrentStep(int step) {
    if (step >= 0 && step <= 2) {
      _currentStep = step;
      notifyListeners();
    }
  }

  void nextStep() {
    if (_currentStep < 2) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void updateUserDetails({String? name, String? email, String? phone}) {
    if (name != null) _userDetails.name = name;
    if (email != null) _userDetails.email = email;
    if (phone != null) _userDetails.phone = phone;
    notifyListeners();
  }

  void updateShippingAddress({
    String? addressLine,
    String? city,
    String? state,
    String? pincode,
  }) {
    if (addressLine != null) _shippingAddress.addressLine = addressLine;
    if (city != null) _shippingAddress.city = city;
    if (state != null) _shippingAddress.state = state;
    if (pincode != null) _shippingAddress.pincode = pincode;
    notifyListeners();
  }

  void updatePaymentMethod(String method) {
    _paymentDetails.method = method;
    notifyListeners();
  }

  Order placeOrder(List<CartItem> items, double totalAmount) {
    final order = Order(
      orderId: 'ORD${DateTime.now().millisecondsSinceEpoch}',
      items: List.from(items),
      userDetails: _userDetails,
      shippingAddress: _shippingAddress,
      paymentDetails: _paymentDetails,
      totalAmount: totalAmount,
      orderDate: DateTime.now(),
    );
    _lastOrder = order;
    notifyListeners();
    return order;
  }

  void resetCheckout() {
    _currentStep = 0;
    _userDetails.name = '';
    _userDetails.email = '';
    _userDetails.phone = '';
    _shippingAddress.addressLine = '';
    _shippingAddress.city = '';
    _shippingAddress.state = '';
    _shippingAddress.pincode = '';
    _paymentDetails.method = '';
    notifyListeners();
  }
}
