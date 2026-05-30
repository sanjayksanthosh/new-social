import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';
import '../services/mock_service.dart';

class ProfileViewModel extends ChangeNotifier {
  UserModel? _user;
  List<Post> _userPosts = [];
  bool _isLoading = false;

  UserModel? get user => _user;
  List<Post> get userPosts => _userPosts;
  bool get isLoading => _isLoading;

  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await FirebaseService.getCurrentUser();
      if (_user == null) {
        _user = MockService.currentUser;
      }
      print('[Profile] Fetched user: ${_user?.username ?? "null"}');
      final userId = _user?.id;
      if (userId != null) {
        _userPosts = await FirebaseService.getUserPosts(userId);
        if (_userPosts.isEmpty) {
          _userPosts = MockService.getMockPosts();
        }
        print('[Profile] Fetched ${_userPosts.length} user posts');
      }
    } catch (e, stackTrace) {
      print('[Profile] ERROR: Failed to fetch profile: $e');
      _user = MockService.currentUser;
      _userPosts = MockService.getMockPosts();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseService.signOut();
  }
}
