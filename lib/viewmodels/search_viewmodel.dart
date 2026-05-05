import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/mock_service.dart';

class SearchViewModel extends ChangeNotifier {
  List<Post> _explorePosts = [];
  bool _isLoading = false;

  List<Post> get explorePosts => _explorePosts;
  bool get isLoading => _isLoading;

  Future<void> fetchExplorePosts() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    // Simulate more posts for explore
    _explorePosts = MockService.getMockPosts();
    _explorePosts.addAll(MockService.getMockPosts());
    _explorePosts.shuffle();

    _isLoading = false;
    notifyListeners();
  }
}
