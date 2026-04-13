import 'package:flutter/foundation.dart';
import '../data/api/api_service.dart';
import '../data/db/auth_repository.dart';
import '../data/model/story.dart';

enum StoryState { initial, loading, loaded, error }

class StoryProvider extends ChangeNotifier {
  final ApiService apiService;
  final AuthRepository authRepository;

  StoryProvider({required this.apiService, required this.authRepository});

  StoryState _state = StoryState.initial;
  StoryState get state => _state;

  List<Story> _stories = [];
  List<Story> get stories => _stories;

  String? _message;
  String? get message => _message;

  Future<void> fetchStories() async {
    _state = StoryState.loading;
    notifyListeners();

    try {
      final token = await authRepository.getToken();
      if (token == null) {
        _state = StoryState.error;
        _message = "Token not found";
        notifyListeners();
        return;
      }

      final response = await apiService.getStories(token);
      _stories = response.listStory;
      _state = StoryState.loaded;
      notifyListeners();
    } catch (e) {
      _state = StoryState.error;
      _message = e.toString();
      notifyListeners();
    }
  }

  Future<Story?> getStoryDetail(String id) async {
     try {
      final token = await authRepository.getToken();
      if (token == null) return null;

      final response = await apiService.getStoryDetail(token, id);
      return response.listStory.first;
    } catch (e) {
      return null;
    }
  }
}
