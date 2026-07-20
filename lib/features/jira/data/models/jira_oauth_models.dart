typedef JiraJsonMap = Map<String, dynamic>;

int? _nullableInt(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text),
      _ => null,
    };

class JiraOAuthTokens {
  const JiraOAuthTokens({
    required this.cloudId,
    required this.accessToken,
    required this.refreshToken,
    this.expiresIn,
  });

  factory JiraOAuthTokens.fromJson(JiraJsonMap json) => JiraOAuthTokens(
        cloudId: json['cloudId']?.toString() ?? '',
        accessToken: json['accessToken']?.toString() ?? '',
        refreshToken: json['refreshToken']?.toString() ?? '',
        expiresIn: _nullableInt(json['expiresIn']),
      );

  final String cloudId;
  final String accessToken;
  final String refreshToken;
  final int? expiresIn;

  JiraJsonMap toIntegrationJson(String projectKey) => {
        'cloudId': cloudId,
        'accessToken': accessToken,
        'refreshToken': refreshToken.isEmpty ? null : refreshToken,
        'expiresIn': expiresIn,
        'projectKey': projectKey,
      };
}
