// Add this to data_models.dart after the other classes
class UserSession {
  final String userId;
  final String username;
  final String email;
  final String avatarUrl;
  final bool isLoggedIn;

  UserSession({
    required this.userId,
    required this.username,
    required this.email,
    required this.avatarUrl,
    required this.isLoggedIn,
  });
}