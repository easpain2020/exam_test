import 'package:examen_test/models/quiz_result.dart';
import 'package:examen_test/models/models.dart';

class User {
  String username;
  String password;
  String? profilePicturePath;

  User({
    required this.username,
    required this.password,
    this.profilePicturePath,
  });
}

class UserManager {
  static final UserManager _instance = UserManager._internal();

  factory UserManager() {
    return _instance;
  }

  UserManager._internal();

  User _currentUser = User(
    username: 'ignacio',
    password: '123456',
  ); // Mock user
  final List<QuizResult> _quizResults = [];

  User get currentUser => _currentUser;
  List<QuizResult> get quizResults => _quizResults;

  void updateUsername(String newUsername) {
    _currentUser.username = newUsername;
  }

  void updateProfilePicture(String? newPath) {
    _currentUser.profilePicturePath = newPath;
  }

  void login(String username, String password) {
    // In a real app, you would validate credentials here
    _currentUser = User(username: username, password: password);
  }

  void addQuizResult(QuizResult result) {
    _quizResults.add(result);
  }
}

final UserManager userManager = UserManager();
