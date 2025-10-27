import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;
import 'data_models.dart';

class AuthService with ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;
  List<User> _users = [];
  bool _isLoading = true;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  List<User> get allUsers => _users;

  AuthService() {
    init();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _loadUsers();
    await checkLoginState();
    _isLoading = false;
    notifyListeners();
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _usersFile async {
    final path = await _localPath;
    return File('$path/users.json');
  }

  Future<void> _loadUsers() async {
    try {
      final file = await _usersFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        if (contents.isNotEmpty) {
          final List<dynamic> jsonList = json.decode(contents);
          _users = jsonList.map((json) => User.fromJson(json)).toList();
        } else {
          _users = [];
        }
      } else {
        _users = [];
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error loading users: $e");
      _users = [];
    }
  }

  Future<void> _saveUsers() async {
    try {
      final file = await _usersFile;
      final jsonList = _users.map((user) => user.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      // ignore: avoid_print
      print("Error saving users: $e");
    }
  }

  Future<String> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    if (_isLoading) return 'Service is initializing, please wait.';
    
    if (_users.any((user) => user.username.toLowerCase() == username.toLowerCase())) {
      return 'Username already exists.';
    }
    if (_users.any((user) => user.email.toLowerCase() == email.toLowerCase())) {
      return 'Email already registered.';
    }

    final newUser = User(
      id: const Uuid().v4(),
      username: username,
      email: email,
      password: password, // In a real app, hash this password!
      avatarUrl: 'https://i.pravatar.cc/150?u=${const Uuid().v4()}',
      bio: 'New user on Studify!',
      followerIds: [],
      followingIds: [],
    );

    _users.add(newUser);
    await _saveUsers();
    return 'success';
  }

  Future<User?> login(String emailOrUsername, String password) async {
    if (_isLoading) return null;
    try {
      final user = _users.firstWhere(
        (user) =>
            (user.email.toLowerCase() == emailOrUsername.toLowerCase() ||
                user.username.toLowerCase() == emailOrUsername.toLowerCase()) &&
            user.password == password,
      );
      _currentUser = user;
      _isLoggedIn = true;
      await _saveLoginState(user);
      notifyListeners();
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loggedInUserId');
    notifyListeners();
  }

  Future<void> _saveLoginState(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loggedInUserId', user.id);
  }

  Future<void> checkLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('loggedInUserId');

    if (userId != null) {
      try {
        _currentUser = _users.firstWhere((user) => user.id == userId);
        _isLoggedIn = true;
      } catch (e) {
        _currentUser = null;
        _isLoggedIn = false;
      }
    } else {
      _currentUser = null;
      _isLoggedIn = false;
    }
  }

  User? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }
  
  bool isFollowing(String targetUserId) {
    return _currentUser?.followingIds.contains(targetUserId) ?? false;
  }
  
  Future<void> toggleFollow(String targetUserId) async {
    if (_currentUser == null || _currentUser!.id == targetUserId) return;

    final currentUserIndex = _users.indexWhere((u) => u.id == _currentUser!.id);
    final targetUserIndex = _users.indexWhere((u) => u.id == targetUserId);

    if (currentUserIndex == -1 || targetUserIndex == -1) return;

    final isCurrentlyFollowing = _users[currentUserIndex].followingIds.contains(targetUserId);

    if (isCurrentlyFollowing) {
      _users[currentUserIndex].followingIds.remove(targetUserId);
      _users[targetUserIndex].followerIds.remove(_currentUser!.id);
    } else {
      _users[currentUserIndex].followingIds.add(targetUserId);
      _users[targetUserIndex].followerIds.add(_currentUser!.id);
    }
    
    // Update the currentUser instance
    _currentUser = _users[currentUserIndex];

    await _saveUsers();
    notifyListeners();
  }

  Future<void> updateUserProfile({String? username, String? bio, File? avatarFile}) async {
    if (_currentUser == null) return;
    
    if (username != null && username != _currentUser!.username) {
        if (_users.any((user) => user.username.toLowerCase() == username.toLowerCase() && user.id != _currentUser!.id)) {
            throw Exception('Username already taken.');
        }
    }

    String? newAvatarPath;
    if (avatarFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${const Uuid().v4()}${p.extension(avatarFile.path)}';
      final savedImage = await avatarFile.copy('${appDir.path}/$fileName');
      newAvatarPath = savedImage.path;
    }

    int userIndex = _users.indexWhere((user) => user.id == _currentUser!.id);
    if (userIndex != -1) {
      final updatedUser = _users[userIndex].copyWith(
        username: username,
        bio: bio,
        avatarUrl: newAvatarPath,
      );
      _users[userIndex] = updatedUser;
      _currentUser = updatedUser;
      await _saveUsers();
      notifyListeners();
    }
  }
}