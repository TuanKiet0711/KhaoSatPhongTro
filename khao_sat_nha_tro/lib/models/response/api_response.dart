class ApiResponse<T> {
  final int? status;
  final bool isSuccess;
  final String message;
  final T? data;

  ApiResponse({
    this.status,
    required this.isSuccess,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    final rawData = json['data'];
    return ApiResponse<T>(
      status: json['status'] as int? ?? 200,
      isSuccess: json['isSuccess'] as bool? ?? false,
      message: (json['message'] ?? '').toString(),
      data: rawData != null && fromJsonT != null ? fromJsonT(rawData) : rawData as T?,
    );
  }

  factory ApiResponse.error(String message, {int? status}) {
    return ApiResponse<T>(
      status: status ?? 500,
      isSuccess: false,
      message: message,
      data: null,
    );
  }
}
