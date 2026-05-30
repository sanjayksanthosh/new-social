import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/firebase_service.dart';

class SearchViewModel extends ChangeNotifier {
  List<Post> _explorePosts = [];
  bool _isLoading = false;

  List<Post> get explorePosts => _explorePosts;
  bool get isLoading => _isLoading;

  Future<void> fetchExplorePosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _explorePosts = await FirebaseService.getExplorePosts();
      print('[Search] Fetched ${_explorePosts.length} explore posts');
    } catch (e, stackTrace) {
      print('[Search] ERROR: Failed to fetch explore posts: $e');
      print('[Search] StackTrace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }
}
