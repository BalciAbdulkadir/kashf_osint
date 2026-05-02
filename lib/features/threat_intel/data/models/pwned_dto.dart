class PwnedDto {
  final String name;

  PwnedDto({required this.name});

  factory PwnedDto.fromJson(Map<String, dynamic> json) {
    return PwnedDto(
      name: json['Name'] as String? ?? 'Bilinmeyen Sızıntı',
    );
  }
}
