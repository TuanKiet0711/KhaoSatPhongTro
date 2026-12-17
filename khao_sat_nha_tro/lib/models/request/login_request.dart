class LoginRequest {
  final String maCtv;
  final String matKhau;
  final String deviceId;

  LoginRequest({
    required this.maCtv,
    required this.matKhau,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() => {
        'maCtv': maCtv,
        'matKhau': matKhau,
        'deviceId': deviceId,
      };
}
