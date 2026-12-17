class LoginResponse {
  final String accessToken;
  final String maCtv;
  final String hoTen;
  final String? soDienThoai;

  LoginResponse({
    required this.accessToken,
    required this.maCtv,
    required this.hoTen,
    this.soDienThoai,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: (json['accessToken'] ?? '').toString(),
      maCtv: (json['maCtv'] ?? '').toString(),
      hoTen: (json['hoTen'] ?? '').toString(),
      soDienThoai: json['soDienThoai']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'maCtv': maCtv,
        'hoTen': hoTen,
        'soDienThoai': soDienThoai,
      };
}
