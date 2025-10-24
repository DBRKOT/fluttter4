class Settings {
  final bool isDarkTheme;
  final String userName;

  const Settings({
    required this.isDarkTheme,
    required this.userName,
  });

  Settings copyWith({
    bool? isDarkTheme,
    String? userName,
  }) {
    return Settings(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkTheme': isDarkTheme,
      'userName': userName,
    };
  }

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      isDarkTheme: json['isDarkTheme'] ?? false,
      userName: json['userName'] ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Settings &&
        other.isDarkTheme == isDarkTheme &&
        other.userName == userName;
  }

  @override
  int get hashCode => isDarkTheme.hashCode ^ userName.hashCode;
}
