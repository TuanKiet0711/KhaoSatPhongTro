class BaseResult<T> {
  final bool isSuccess;
  final T? data;
  final String message;
  final int? statusCode;

  BaseResult({
    required this.isSuccess,
    this.data,
    required this.message,
    this.statusCode,
  });

  factory BaseResult.ok(T? data, {String message = 'Thành công', int? statusCode = 200}) {
    return BaseResult<T>(
      isSuccess: true,
      data: data,
      message: message,
      statusCode: statusCode,
    );
  }

  factory BaseResult.fail(String message, {int? statusCode}) {
    return BaseResult<T>(
      isSuccess: false,
      data: null,
      message: message,
      statusCode: statusCode,
    );
  }
}
