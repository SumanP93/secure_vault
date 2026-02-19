import 'dart:convert';
import '../../domain/entities/account_entity.dart';

class AccountModel extends AccountEntity {
  const AccountModel({
    required super.id,
    required super.icon,
    required super.websiteName,
    required super.username,
    required super.password,
    super.category,
    super.mobile,
    super.description,
    super.url,
    super.customFields,
    required super.createdAt,
    required super.updatedAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'icon': icon,
      'website_name': websiteName,
      'username': username,
      'password': password,
      'category': category,
      'mobile': mobile,
      'description': description,
      'url': url,
      'custom_fields': customFields != null ? jsonEncode(customFields!.map((e) => e.toJson()).toList()) : null,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create from JSON
  factory AccountModel.fromJson(Map<String, dynamic> json) {
    List<CustomField>? customFields;
    if (json['custom_fields'] != null) {
      final decoded = jsonDecode(json['custom_fields'] as String) as List;
      customFields = decoded.map((e) => CustomField.fromJson(e as Map<String, dynamic>)).toList();
    }

    return AccountModel(
      id: json['id'] as String,
      icon: json['icon'] as String,
      websiteName: json['website_name'] as String,
      username: json['username'] as String,
      password: json['password'] as String,
      category: json['category'] as String?,
      mobile: json['mobile'] as String?,
      description: json['description'] as String?,
      url: json['url'] as String?,
      customFields: customFields,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at'] as int),
    );
  }

  // Convert from Entity
  factory AccountModel.fromEntity(AccountEntity entity) {
    return AccountModel(
      id: entity.id,
      icon: entity.icon,
      websiteName: entity.websiteName,
      username: entity.username,
      password: entity.password,
      category: entity.category,
      mobile: entity.mobile,
      description: entity.description,
      url: entity.url,
      customFields: entity.customFields,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert to Entity
  AccountEntity toEntity() {
    return AccountEntity(
      id: id,
      icon: icon,
      websiteName: websiteName,
      username: username,
      password: password,
      category: category,
      mobile: mobile,
      description: description,
      url: url,
      customFields: customFields,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
