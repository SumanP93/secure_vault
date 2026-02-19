class AccountEntity {
  final String id;
  final String icon;
  final String websiteName;
  final String username;
  final String password;
  final String? category;
  final String? mobile;
  final String? description;
  final String? url;
  final List<CustomField>? customFields;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AccountEntity({
    required this.id,
    required this.icon,
    required this.websiteName,
    required this.username,
    required this.password,
    this.category,
    this.mobile,
    this.description,
    this.url,
    this.customFields,
    required this.createdAt,
    required this.updatedAt,
  });

  AccountEntity copyWith({
    String? id,
    String? icon,
    String? websiteName,
    String? username,
    String? password,
    String? category,
    String? mobile,
    String? description,
    String? url,
    List<CustomField>? customFields,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountEntity(
      id: id ?? this.id,
      icon: icon ?? this.icon,
      websiteName: websiteName ?? this.websiteName,
      username: username ?? this.username,
      password: password ?? this.password,
      category: category ?? this.category,
      mobile: mobile ?? this.mobile,
      description: description ?? this.description,
      url: url ?? this.url,
      customFields: customFields ?? this.customFields,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CustomField {
  final String label;
  final String value;

  const CustomField({required this.label, required this.value});

  Map<String, dynamic> toJson() => {'label': label, 'value': value};

  factory CustomField.fromJson(Map<String, dynamic> json) =>
      CustomField(label: json['label'] as String, value: json['value'] as String);
}
