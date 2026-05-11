import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/cuisine_screen.dart';
import '../screens/menu/food_list_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/payment/payment_success_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/forgot-password':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const CuisineScreen());
      case '/food-list':
        final cuisineType = settings.arguments as String?;
        return MaterialPageRoute(builder: (_) => FoodListScreen(cuisineType: cuisineType ?? ''));
      case '/cart':
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case '/payment-success':
        final amount = settings.arguments as double?;
        return MaterialPageRoute(builder: (_) => PaymentSuccessScreen(totalPay: amount ?? 0.0));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
