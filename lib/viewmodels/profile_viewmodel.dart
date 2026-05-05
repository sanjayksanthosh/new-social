import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/mock_service.dart';

class ProfileViewModel extends ChangeNotifier {
  User? _user;
  List<Post> _userPosts = [];
  bool _isLoading = false;

  User? get user => _user;
  List<Post> get userPosts => _userPosts;
  bool get isLoading => _isLoading;

  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));
    _user = MockService.currentUser;
    // For simplicity, we just filter mock posts or use a subset
    _userPosts = MockService.getMockPosts(); 

    _isLoading = false;
    notifyListeners();
  }
}
