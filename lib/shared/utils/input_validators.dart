/// Kullanıcı girdileri için saf doğrulama yardımcıları.
class InputValidators {
  InputValidators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _ipv4 = RegExp(
    r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
  );
  static final _domain = RegExp(
    r'^(?=.{1,253}$)([a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}$',
  );

  static bool isEmail(String input) => _email.hasMatch(input.trim());

  static bool isIpv4(String input) => _ipv4.hasMatch(input.trim());

  /// IPv6 için kaba kontrol: en az iki ':' ve yalnızca hex/':'/'.' karakterleri.
  static bool isIpv6(String input) {
    final s = input.trim();
    return ':'.allMatches(s).length >= 2 &&
        RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(s);
  }

  static bool isDomain(String input) => _domain.hasMatch(input.trim());

  static bool isIpOrDomain(String input) =>
      isIpv4(input) || isIpv6(input) || isDomain(input);

  /// http(s) şeması olan, host'u olan bir URL mi?
  static bool isHttpUrl(String input) {
    final uri = Uri.tryParse(input.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
