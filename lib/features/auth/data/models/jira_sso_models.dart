typedef JiraSsoJsonMap = Map<String, dynamic>;

int? _nullableInt(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text),
      _ => null,
    };

class JiraSsoProfile {
  const JiraSsoProfile({
    required this.email,
    required this.name,
    required this.jiraAccountId,
  });

  factory JiraSsoProfile.fromJson(JiraSsoJsonMap json) => JiraSsoProfile(
        email: json['email']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        jiraAccountId: json['jiraAccountId']?.toString() ?? '',
      );

  final String email;
  final String name;
  final String jiraAccountId;
}

class JiraSsoCallbackResult {
  const JiraSsoCallbackResult({
    required this.isNewUser,
    required this.profile,
    required this.accessToken,
    required this.refreshToken,
    this.expiresIn,
  });

  factory JiraSsoCallbackResult.fromJson(JiraSsoJsonMap json) {
    final profileJson = json['profile'];
    return JiraSsoCallbackResult(
      isNewUser: json['isNewUser'] == true,
      profile: JiraSsoProfile.fromJson(
        profileJson is JiraSsoJsonMap ? profileJson : const <String, dynamic>{},
      ),
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      expiresIn: _nullableInt(json['expiresIn']),
    );
  }

  final bool isNewUser;
  final JiraSsoProfile profile;
  final String accessToken;
  final String refreshToken;
  final int? expiresIn;
}
