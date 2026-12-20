import '../../../../core/errors/failures.dart';

class PwnedDto {
  final String name;

  PwnedDto({required this.name});

  /// XposedOrNot `check-email` yanıtını okur.
  ///
  /// Kayıt varsa `{"breaches": [["Adobe", ...]]}`, yoksa HTTP 200 ile
  /// `{"Error": "Not found"}` döner. Tanınmayan bir yanıt "temiz" sayılmaz,
  /// [Failure] fırlatılır.
  static List<PwnedDto> listFromResponse(Object? data) {
    if (data is Map) {
      if (data['Error'] == 'Not found') return [];
      final breaches = data['breaches'];
      if (breaches is List) {
        final names = breaches
            .expand((group) => group is List ? group : [group])
            .whereType<String>()
            .toList();
        if (names.isNotEmpty) {
          return names.map((name) => PwnedDto(name: name)).toList();
        }
      }
    }
    throw const Failure('XposedOrNot beklenmeyen bir yanıt verdi.');
  }
}
