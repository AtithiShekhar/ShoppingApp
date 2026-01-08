import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/checkout_provider.dart';
import '../widgets/step_indicator.dart';
import '../widgets/custom_text_field.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final PageController _pageController = PageController();
  final _formKeys = [GlobalKey<FormState>(), GlobalKey<FormState>(), GlobalKey<FormState>()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CheckoutProvider>(context, listen: false).resetCheckout();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
    checkoutProvider.setCurrentStep(step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _nextStep() {
    final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
    final currentStep = checkoutProvider.currentStep;

    if (!_formKeys[currentStep].currentState!.validate()) {
      return;
    }

    if (currentStep < 2) {
      _goToStep(currentStep + 1);
    }
  }

  void _previousStep() {
    final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
    if (checkoutProvider.currentStep > 0) {
      _goToStep(checkoutProvider.currentStep - 1);
    }
  }

  void _placeOrder() {
    final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    if (!_formKeys[2].currentState!.validate()) {
      return;
    }

    if (!checkoutProvider.canPlaceOrder) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a payment method'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final order = checkoutProvider.placeOrder(
      cartProvider.items,
      cartProvider.totalAmount,
    );

    cartProvider.clearCart();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(order: order),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkoutProvider = Provider.of<CheckoutProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          StepIndicator(
            currentStep: checkoutProvider.currentStep,
            totalSteps: 3,
            stepLabels: const ['Details', 'Address', 'Payment'],
          ),
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity != null) {
                  if (details.primaryVelocity! < -500) {
                    if (checkoutProvider.currentStep < 2 &&
                        _formKeys[checkoutProvider.currentStep].currentState!.validate()) {
                      _nextStep();
                    }
                  } else if (details.primaryVelocity! > 500) {
                    _previousStep();
                  }
                }
              },
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  checkoutProvider.setCurrentStep(index);
                },
                children: [
                  _buildUserDetailsStep(checkoutProvider),
                  _buildShippingAddressStep(checkoutProvider),
                  _buildPaymentStep(checkoutProvider, cartProvider),
                ],
              ),
            ),
          ),
          _buildBottomButtons(checkoutProvider),
        ],
      ),
    );
  }

  Widget _buildUserDetailsStep(CheckoutProvider checkoutProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please enter your contact details',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Full Name',
              hint: 'Enter your full name',
              initialValue: checkoutProvider.userDetails.name,
              onChanged: (value) {
                checkoutProvider.updateUserDetails(name: value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                if (value.length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
              prefixIcon: const Icon(Icons.person_outline),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email Address',
              hint: 'Enter your email',
              initialValue: checkoutProvider.userDetails.email,
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                checkoutProvider.updateUserDetails(email: value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Phone Number',
              hint: 'Enter your phone number',
              initialValue: checkoutProvider.userDetails.phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (value) {
                checkoutProvider.updateUserDetails(phone: value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your phone number';
                }
                if (value.length < 10) {
                  return 'Please enter a valid 10-digit phone number';
                }
                return null;
              },
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingAddressStep(CheckoutProvider checkoutProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shipping Address',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Where should we deliver your order?',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Address Line',
              hint: 'Street address, apartment, etc.',
              initialValue: checkoutProvider.shippingAddress.addressLine,
              maxLines: 2,
              onChanged: (value) {
                checkoutProvider.updateShippingAddress(addressLine: value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your address';
                }
                return null;
              },
              prefixIcon: const Icon(Icons.home_outlined),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'City',
              hint: 'Enter your city',
              initialValue: checkoutProvider.shippingAddress.city,
              onChanged: (value) {
                checkoutProvider.updateShippingAddress(city: value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your city';
                }
                return null;
              },
              prefixIcon: const Icon(Icons.location_city_outlined),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'State',
                    hint: 'Enter state',
                    initialValue: checkoutProvider.shippingAddress.state,
                    onChanged: (value) {
                      checkoutProvider.updateShippingAddress(state: value);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Pincode',
                    hint: 'Enter pincode',
                    initialValue: checkoutProvider.shippingAddress.pincode,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: (value) {
                      checkoutProvider.updateShippingAddress(pincode: value);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (value.length < 5) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStep(CheckoutProvider checkoutProvider, CartProvider cartProvider) {
    final paymentMethods = [
      {'id': 'card', 'name': 'Credit/Debit Card', 'icon': Icons.credit_card},
      {'id': 'upi', 'name': 'UPI', 'icon': Icons.account_balance},
      {'id': 'cod', 'name': 'Cash on Delivery', 'icon': Icons.money},
      {'id': 'netbanking', 'name': 'Net Banking', 'icon': Icons.account_balance_wallet},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[2],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select your preferred payment method',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ...paymentMethods.map((method) {
              final isSelected = checkoutProvider.paymentDetails.method == method['id'];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    checkoutProvider.updatePaymentMethod(method['id'] as String);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected
                          ? Theme.of(context).primaryColor.withOpacity(0.05)
                          : Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          method['icon'] as IconData,
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.grey[600],
                        ),
                        const SizedBox(width: 16),
                        Text(
                          method['name'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: Theme.of(context).primaryColor,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Items (${cartProvider.itemCount})',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text('₹${cartProvider.totalAmount.toStringAsFixed(2)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Shipping',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const Text(
                        'FREE',
                        style: TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '₹${cartProvider.totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons(CheckoutProvider checkoutProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (checkoutProvider.currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Theme.of(context).primaryColor),
                  ),
                  child: const Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (checkoutProvider.currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: checkoutProvider.currentStep > 0 ? 2 : 1,
              child: ElevatedButton(
                onPressed: checkoutProvider.currentStep < 2 ? _nextStep : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  checkoutProvider.currentStep < 2 ? 'Continue' : 'Place Order',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
