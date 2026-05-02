class PwnedEntity {
  final String email;
  final bool isPwned;
  final List<String> breaches;

  PwnedEntity({
    required this.email,
    required this.isPwned,
    required this.breaches,
  });
}
