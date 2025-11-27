
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final Uuid _uuid = const Uuid();

  User? _currentUser;
  User? get currentUser => _currentUser;

  // Initialize auth service
  Future<void> initialize() async {
    await _loadCurrentUser();
  }

  // Load current user from shared preferences
  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user_id');

    if (userId != null) {
      _currentUser = await _db.getUser(userId);
    }
  }

  // Save current user to shared preferences
  Future<void> _saveCurrentUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', user.id);
    _currentUser = user;
  }

  // Clear current user
  Future<void> _clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    _currentUser = null;
  }

  // Register new user
  Future<User?> register({
    required String email,
    required String password,
    required String name,
    String? phone,
    UserRole role = UserRole.kasir,
  }) async {
    try {
      // Create Firebase user
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create local user
      final user = User(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
        createdAt: DateTime.now(),
      );

      // Save to local database
      await _db.insertUser(user);

      // Auto login
      await _saveCurrentUser(user);

      return user;
    } catch (e) {
      // If Firebase fails, try local registration
      return await _registerLocal(email, password, name, phone, role);
    }
  }

  // Local registration fallback
  Future<User?> _registerLocal(
    String email,
    String password,
    String name,
    String? phone,
    UserRole role,
  ) async {
    // Check if email already exists
    final existingUsers = await _db.getAllUsers();
    if (existingUsers.any((user) => user.email == email)) {
      throw Exception('Email already exists');
    }

    // Create local user
    final user = User(
      id: _uuid.v4(),
      email: email,
      name: name,
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
    );

    // Save to local database
    await _db.insertUser(user);

    // Auto login
    await _saveCurrentUser(user);

    return user;
  }

  // Login
  Future<User?> login(String email, String password) async {
    try {
      // Try Firebase login first
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get user from local database
      final user = await _db.getUser(userCredential.user!.uid);
      if (user != null) {
        await _saveCurrentUser(user);
        return user;
      }
    } catch (e) {
      // Fallback to local login
      return await _loginLocal(email, password);
    }

    return null;
  }

  // Local login
  Future<User?> _loginLocal(String email, String password) async {
    final users = await _db.getAllUsers();
    final user = users.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    // For local auth, we'll skip password verification for simplicity
    // In production, you should hash and verify passwords
    await _saveCurrentUser(user);
    return user;
  }

  // Login with Google
  Future<User?> loginWithGoogle() async {
    try {
      final googleProvider = firebase_auth.GoogleAuthProvider();
      final userCredential = await _firebaseAuth.signInWithProvider(googleProvider);

      // Check if user exists in local database
      var user = await _db.getUser(userCredential.user!.uid);

      if (user == null) {
        // Create new user
        user = User(
          id: userCredential.user!.uid,
          email: userCredential.user!.email!,
          name: userCredential.user!.displayName ?? 'Google User',
          role: UserRole.kasir,
          createdAt: DateTime.now(),
        );
        await _db.insertUser(user);
      }

      await _saveCurrentUser(user);
      return user;
    } catch (e) {
      throw Exception('Google login failed: $e');
    }
  }

  // Login with phone (OTP)
  Future<String> loginWithPhone(String phoneNumber) async {
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (credential) async {
          // Auto verification
          final userCredential = await _firebaseAuth.signInWithCredential(credential);
          await _handlePhoneLogin(userCredential);
        },
        verificationFailed: (e) {
          throw Exception('Phone verification failed: $e');
        },
        codeSent: (verificationId, resendToken) {
          // Code sent - return verification ID for manual verification
        },
        codeAutoRetrievalTimeout: (verificationId) {},
      );

      // Return verification ID (simplified)
      return 'verification_id';
    } catch (e) {
      throw Exception('Phone login failed: $e');
    }
  }

  // Verify OTP
  Future<User?> verifyOTP(String verificationId, String smsCode) async {
    try {
      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      return await _handlePhoneLogin(userCredential);
    } catch (e) {
      throw Exception('OTP verification failed: $e');
    }
  }

  Future<User?> _handlePhoneLogin(firebase_auth.UserCredential userCredential) async {
    var user = await _db.getUser(userCredential.user!.uid);

    if (user == null) {
      final phoneNumber = userCredential.user!.phoneNumber;
      user = User(
        id: userCredential.user!.uid,
        email: phoneNumber ?? '${userCredential.user!.uid}@phone.local',
        name: phoneNumber ?? 'Phone User',
        phone: phoneNumber,
        role: UserRole.kasir,
        createdAt: DateTime.now(),
      );
      await _db.insertUser(user);
    }

    await _saveCurrentUser(user);
    return user;
  }

  // Forgot password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      // For local users, just show success message
      // In production, implement email service
    }
  }

  // Logout
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await _clearCurrentUser();
  }

  // Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  // Check user role permissions
  bool hasPermission(UserRole requiredRole) {
    if (_currentUser == null) return false;

    final roleHierarchy = {
      UserRole.kasir: 1,
      UserRole.supervisor: 2,
      UserRole.admin: 3,
    };

    return roleHierarchy[_currentUser!.role]! >= roleHierarchy[requiredRole]!;
  }

  // Get all users (admin only)
  Future<List<User>> getAllUsers() async {
    if (!hasPermission(UserRole.admin)) {
      throw Exception('Insufficient permissions');
    }
    return await _db.getAllUsers();
  }

  // Update user
  Future<void> updateUser(User user) async {
    if (_currentUser?.id != user.id && !hasPermission(UserRole.admin)) {
      throw Exception('Insufficient permissions');
    }
    await _db.updateUser(user);
    if (_currentUser?.id == user.id) {
      _currentUser = user;
    }
  }
}
