import '../../domain/entities/recon_entity.dart';

class ReconDto {
  final String? status;
  final String? message;
  final String? country;
  final String? city;
  final String? isp;
  final String? query;

  ReconDto({
    this.status,
    this.message,
    this.country,
    this.city,
    this.isp,
    this.query,
  });

  factory ReconDto.fromJson(Map<String, dynamic> json) {
    return ReconDto(
      status: json['status'] as String?,
      message: json['message'] as String?,
      country: json['country'] as String?,
      city: json['city'] as String?,
      isp: json['isp'] as String?,
      query: json['query'] as String?,
    );
  }

  ReconEntity toEntity() {
    return ReconEntity(
      ip: query ?? 'Bilinmiyor',
      country: country ?? 'Bilinmiyor',
      city: city ?? 'Bilinmiyor',
      isp: isp ?? 'Bilinmiyor',
    );
  }
}
