import 'package:dms_app/utils/color_constants.dart';
import 'package:flutter/material.dart';

enum AuthStatus { authenticated, unauthenticated }

enum UserRole {
  sr("seller_rep", "Seller Representative", "SR", Icons.sell),
  dealer("dealer", "Dealer", "Dealer", Icons.storefront_rounded),
  retailer("retailer", "Retailer", "Retailer", Icons.shopping_bag),
  mechanic("mechanic", "Workshop", "Workshop", Icons.car_repair);

  final String value;
  final String displayName;
  final String loaderName;
  final IconData iconData;

  const UserRole(this.value, this.displayName, this.loaderName, this.iconData);

  static UserRole? fromValue(String? value) {
    final providedRole = value?.toLowerCase();

    return UserRole.values
        .where((role) => role.value == providedRole)
        .cast<UserRole?>()
        .firstOrNull;
  }

  static Color getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.sr:
        return ColorConstants.lightTertiaryFixed;
      case UserRole.dealer:
        return ColorConstants.lightPrimaryColor;
      case UserRole.retailer:
        return ColorConstants.lightSecondaryColor;
      case UserRole.mechanic:
        return ColorConstants.lightOnSecondaryContainerColor;
    }
  }
}

class AuthInfo {
  final AuthStatus status;
  final String login;
  final String token;
  final String? name;
  final UserRole? appRole;
  final String? avatarUrl;
  final String? message;

  const AuthInfo({
    required this.status,
    required this.login,
    required this.token,
    required this.appRole,
    this.name,
    this.avatarUrl,
    this.message,
  });

  AuthInfo copyWith({
    AuthStatus? status,
    String? login,
    String? token,
    String? name,
    UserRole? appRole,
    String? avatarUrl,
    String? message,
  }) {
    return AuthInfo(
      status: status ?? this.status,
      login: login ?? this.login,
      token: token ?? this.token,
      name: name ?? this.name,
      appRole: appRole ?? this.appRole,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      message: message ?? this.message,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status.index,
    'login': login,
    'token': token,
    'name': name,
    'app_role': appRole?.value ?? "",
    'avatar_url': avatarUrl,
    'message': message,
  };

  factory AuthInfo.fromJson(Map<String, dynamic> json) {
    return AuthInfo(
      status: AuthStatus.authenticated,
      login: json['login'] as String,
      token: json['token'] as String,
      name: json['name'] as String?,
      appRole: UserRole.fromValue(json['app_role']),
      avatarUrl: json['avatar_url'] as String?,
      message: json['message'] as String?,
    );
  }

  factory AuthInfo.initial() => const AuthInfo(
    status: AuthStatus.unauthenticated,
    login: "",
    token: "",
    appRole: null,
    name: null,
    avatarUrl: null,
    message: null,
  );
}
