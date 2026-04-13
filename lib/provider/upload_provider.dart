import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../data/api/api_service.dart';
import '../data/db/auth_repository.dart';

class UploadProvider extends ChangeNotifier {
  final ApiService apiService;
  final AuthRepository authRepository;

  UploadProvider({required this.apiService, required this.authRepository});

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  String? _message;
  String? get message => _message;

  XFile? _imageFile;
  XFile? get imageFile => _imageFile;

  void setImage(XFile? value) {
    _imageFile = value;
    notifyListeners();
  }

  Future<bool> upload(String description) async {
    if (_imageFile == null) {
      _message = "Please select an image first";
      notifyListeners();
      return false;
    }

    _isUploading = true;
    _message = null;
    notifyListeners();

    try {
      final token = await authRepository.getToken();
      if (token == null) {
        _isUploading = false;
        _message = "Token not found";
        notifyListeners();
        return false;
      }

      final bytes = await _imageFile!.readAsBytes();
      final response = await apiService.addStory(
        token,
        description,
        bytes,
        _imageFile!.name,
      );

      _isUploading = false;
      _message = response.message;
      notifyListeners();
      return !response.error;
    } catch (e) {
      _isUploading = false;
      _message = e.toString();
      notifyListeners();
      return false;
    }
  }
}
