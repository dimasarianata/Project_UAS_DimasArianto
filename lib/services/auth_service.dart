import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sign up with Firebase
  Future<UserCredential?> register(String email, String password, String nama) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Simpan profil nama lokal ke SharedPreferences untuk Dashboard
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_nama', nama);
      await prefs.setString('user_email', email);
      await prefs.setDouble('user_saldo', 500000); // Default dummy balance
      
      return userCredential;
    } catch (e) {
      print("Register Error: " + e.toString());
      return null;
    }
  }

  // Sign in with Firebase
  Future<UserCredential?> login(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);
      if (prefs.getString('user_nama') == null) {
        // Default nama dari prefix email jika kosong
        await prefs.setString('user_nama', email.split('@')[0]);
      }
      if (prefs.getDouble('user_saldo') == null) {
        await prefs.setDouble('user_saldo', 500000);
      }
      
      return userCredential;
    } catch (e) {
      print("Login Error: " + e.toString());
      return null;
    }
  }

  // Log out
  Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_nama');
  }

  // Cek Status Login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user_email');
  }
}
