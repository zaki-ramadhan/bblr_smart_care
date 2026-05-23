class AppActionResult {
  const AppActionResult._({required this.isSuccess, required this.message});

  const AppActionResult.success(String message)
    : this._(isSuccess: true, message: message);

  const AppActionResult.failure(String message)
    : this._(isSuccess: false, message: message);

  final bool isSuccess;
  final String message;
}
