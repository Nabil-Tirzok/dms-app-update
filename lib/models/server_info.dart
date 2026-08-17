enum ServerStatus { checking, connected, disconnected, notConfigured }

class ServerInfo {
  final String baseUrl;
  final String? testUrl;
  final ServerStatus status;
  final ServerStatus testStatus;
  final String? companyName;
  final String? testCompanyName;
  final String? logoUrl;
  final String? testLogoUrl;

  const ServerInfo({
    this.testUrl,
    required this.baseUrl,
    required this.status,
    this.testStatus = ServerStatus.notConfigured,
    this.companyName,
    this.logoUrl,
    this.testCompanyName,
    this.testLogoUrl,
  });

  ServerInfo copyWith({
    String? baseUrl,
    ServerStatus? status,
    ServerStatus? testStatus,
    String? companyName,
    String? logoUrl,
    String? testUrl,
    String? testCompanyName,
    String? testLogoUrl,
  }) {
    return ServerInfo(
      baseUrl: baseUrl ?? this.baseUrl,
      status: status ?? this.status,
      testStatus: testStatus ?? this.testStatus,
      companyName: companyName ?? this.companyName,
      logoUrl: logoUrl ?? this.logoUrl,
      testUrl: testUrl ?? this.testUrl,
      testCompanyName: testCompanyName ?? this.testCompanyName,
      testLogoUrl: testLogoUrl ?? this.testLogoUrl,
    );
  }

  factory ServerInfo.fromJson(
    Map<String, dynamic> json, {
    required String baseUrl,
    required ServerStatus status,
  }) {
    return ServerInfo(
      baseUrl: baseUrl,
      status: status,
      companyName: json['company_name'],
      logoUrl: json['logo_url'],
    );
  }

  factory ServerInfo.fromTestJson(
    Map<String, dynamic> json, {
    required String baseUrl,
    required ServerStatus status,
    required String testBaseUrl,
    required ServerStatus testStatus,
  }) {
    ServerInfo updatedInfo = ServerInfo(
      baseUrl: baseUrl,
      status: status,
      testUrl: testBaseUrl,
      testStatus: testStatus,
      testCompanyName: json['company_name'],
      testLogoUrl: json['logo_url'],
    );

    return updatedInfo;
  }

  factory ServerInfo.fromStorage(Map<String, dynamic> json) {
    return ServerInfo(
      baseUrl: json['baseUrl'],
      status: ServerStatus.values[json['status']],
      companyName: json['companyName'],
      logoUrl: json['logoUrl'],
    );
  }

  Map<String, dynamic> toStorageJson() => {
    'baseUrl': baseUrl,
    'status': status.index,
    'companyName': companyName,
    'logoUrl': logoUrl,
  };

  factory ServerInfo.initial() {
    return const ServerInfo(
      baseUrl: '',
      status: ServerStatus.notConfigured,
      testStatus: ServerStatus.notConfigured,
    );
  }
}
