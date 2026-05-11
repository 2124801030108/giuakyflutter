import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/food_item_model.dart';
import '../models/cuisine_model.dart';
import '../models/cart_item_model.dart';

class AppProvider extends ChangeNotifier {
  UserModel? userLogin;
  List<FoodItem> foodList = [];
  List<Cuisine> cuisineList = [];
  List<CartItem> cartItems = [];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool isRegistering = false;

  AppProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null && user.email != null) {
        if (isRegistering) return;

        try {
          // Normalize email to lowercase for Firestore lookup
          String email = user.email!.toLowerCase().trim();
          var doc = await _firestore.collection('USERS').doc(email).get();
          if (doc.exists) {
            userLogin = UserModel.fromMap(doc.data()!);
            notifyListeners();
          }
        } catch (e) {
          debugPrint("Error fetching user data: $e");
        }
      } else {
        userLogin = null;
        notifyListeners();
      }
    });
  }

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      String normalizedEmail = email.toLowerCase().trim();
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail, 
        password: password
      );
      if (credential.user != null) {
        var doc = await _firestore.collection('USERS').doc(normalizedEmail).get();
        if (doc.exists) {
          userLogin = UserModel.fromMap(doc.data()!);
          notifyListeners();
        } else {
          await _auth.signOut();
          throw 'User profile not found in database.';
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Invalid email or password.';
      }
      throw e.message ?? 'Authentication failed.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    userLogin = null;
    cartItems.clear();
    notifyListeners();
  }

  Future<void> createAccount(String email, String password, String fullName) async {
    isLoading = true;
    isRegistering = true;
    notifyListeners();
    try {
      String normalizedEmail = email.toLowerCase().trim();
      await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      
      UserModel newUser = UserModel(email: normalizedEmail, fullName: fullName, password: password);
      await _firestore.collection('USERS').doc(normalizedEmail).set(newUser.toMap());
      
      // Sign out immediately to allow manual login from the login screen
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw 'This email is already registered.';
      }
      throw e.message ?? 'Registration failed.';
    } finally {
      isLoading = false;
      isRegistering = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    isLoading = true;
    notifyListeners();
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw 'No user found with this email address.';
      } else if (e.code == 'invalid-email') {
        throw 'The email address is not valid.';
      } else {
        throw e.message ?? 'An unknown error occurred.';
      }
    } catch (e) {
      throw 'Failed to send reset email: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCuisines() async {
    // Providing seed data as requested
    cuisineList = [
      Cuisine(id: '1', name: 'Chinese', imageUrl: '🍜'),
      Cuisine(id: '2', name: 'South Indian', imageUrl: '🍛'),
      Cuisine(id: '3', name: 'Beverages', imageUrl: '🍹'),
      Cuisine(id: '4', name: 'North India', imageUrl: '🍲'),
    ];
    notifyListeners();
  }

  Future<void> fetchFoodList() async {
    foodList = [
      FoodItem(id: 'f1', name: 'Noodles', cuisineType: 'Chinese', price: 100, imageUrl: '🍜', description: 'Delicious noodles'),
      FoodItem(id: 'f2', name: 'Fried Rice', cuisineType: 'Chinese', price: 120, imageUrl: '🍚', description: 'Tasty fried rice'),
      FoodItem(id: 'f3', name: 'Dosa', cuisineType: 'South Indian', price: 80, imageUrl: '🫓', description: 'Crispy Dosa'),
      FoodItem(id: 'f4', name: 'Idli', cuisineType: 'South Indian', price: 60, imageUrl: '🥟', description: 'Soft Idli'),
      FoodItem(id: 'f5', name: 'Cocktail', cuisineType: 'Beverages', price: 150, imageUrl: '🍸', description: 'Refreshing cocktail'),
      FoodItem(id: 'f6', name: 'Juice', cuisineType: 'Beverages', price: 50, imageUrl: '🧃', description: 'Fresh juice'),
      FoodItem(id: 'f7', name: 'Dal Makhani', cuisineType: 'North India', price: 200, imageUrl: '🥣', description: 'Rich Dal Makhani'),
      FoodItem(id: 'f8', name: 'Paneer', cuisineType: 'North India', price: 180, imageUrl: '🧀', description: 'Soft Paneer'),
    ];
    notifyListeners();
  }

  void addToCart(FoodItem item) {
    int index = cartItems.indexWhere((element) => element.food.id == item.id);
    if (index != -1) {
      cartItems[index].quantity++;
    } else {
      cartItems.add(CartItem(food: item));
    }
    notifyListeners();
  }

  void updateCartItemQuantity(String itemId, int quantity) {
    int index = cartItems.indexWhere((element) => element.food.id == itemId);
    if (index != -1) {
      if (quantity > 0) {
        cartItems[index].quantity = quantity;
      } else {
        cartItems.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeFromCart(String itemId) {
    cartItems.removeWhere((element) => element.food.id == itemId);
    notifyListeners();
  }

  void clearCart() {
    cartItems.clear();
    notifyListeners();
  }

  double get itemsTotal {
    double total = 0;
    for (var item in cartItems) {
      total += item.subtotal;
    }
    return total;
  }

  double get offerDiscount {
    return itemsTotal > 0 ? 18.0 : 0.0;
  }

  double get taxes {
    return itemsTotal * 0.08;
  }

  double get deliveryCharges {
    return itemsTotal > 0 ? 30.0 : 0.0;
  }

  double get totalPay {
    if (itemsTotal == 0) return 0;
    return itemsTotal - offerDiscount + taxes + deliveryCharges;
  }
}
