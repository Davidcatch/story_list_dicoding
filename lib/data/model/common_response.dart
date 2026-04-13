class CommonResponse {
  final bool error;
  final String message;

  CommonResponse({
    required this.error,
    required this.message,
  });

  factory CommonResponse.fromJson(Map<String, dynamic> json) {
    return CommonResponse(
      error: json['error'],
      message: json['message'],
    );
  }
}
