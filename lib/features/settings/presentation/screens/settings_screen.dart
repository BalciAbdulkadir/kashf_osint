import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/security/api_key_store.dart';
import '../../../../core/theme/app_colors.dart';

/// Her servis için anahtarın kayıtlı olup olmadığı. Anahtarın kendisi UI'a
/// hiçbir zaman geri okunmaz.
final apiKeyPresenceProvider =
    FutureProvider.family<bool, ApiService>((ref, service) async {
  final key = await ref.watch(apiKeyStoreProvider).read(service);
  return key != null;
});

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kashf OSINT - Ayarlar'),
        backgroundColor: AppColors.background,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: AppColors.hackerGreen, height: 2.0),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            '// API Anahtarları',
            style: TextStyle(
              color: AppColors.hackerGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Anahtarlar uygulamanın içine gömülmez; yalnızca bu cihazın güvenli '
            'deposunda (Android Keystore / iOS Keychain) saklanır.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          SizedBox(height: 16),
          _ApiKeyField(service: ApiService.virusTotal),
          SizedBox(height: 16),
          _ApiKeyField(service: ApiService.haveIBeenPwned),
          Divider(color: AppColors.hackerGreen, height: 48),
          Text(
            '// Kullanım Beyanı',
            style: TextStyle(
              color: AppColors.hackerGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sorgular ip-api.com, HaveIBeenPwned ve VirusTotal\'e gönderilir. '
            'Başkasına ait e-posta adreslerini yalnızca açık izinle veya meşru '
            'bir güvenlik amacıyla sorgulayın. Sorgu geçmişi cihazda şifresiz '
            'tutulur; Geçmiş sekmesinden silebilirsiniz.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ApiKeyField extends ConsumerStatefulWidget {
  final ApiService service;

  const _ApiKeyField({required this.service});

  @override
  ConsumerState<_ApiKeyField> createState() => _ApiKeyFieldState();
}

class _ApiKeyFieldState extends ConsumerState<_ApiKeyField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    await ref.read(apiKeyStoreProvider).write(widget.service, value);
    _controller.clear();
    ref.invalidate(apiKeyPresenceProvider(widget.service));
  }

  Future<void> _delete() async {
    await ref.read(apiKeyStoreProvider).delete(widget.service);
    ref.invalidate(apiKeyPresenceProvider(widget.service));
  }

  @override
  Widget build(BuildContext context) {
    final present = ref.watch(apiKeyPresenceProvider(widget.service));
    final saved = present.valueOrNull ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.service.label,
              style: const TextStyle(color: Colors.white),
            ),
            const Spacer(),
            Text(
              saved ? '[KAYITLI]' : '[YOK]',
              style: TextStyle(
                color: saved ? AppColors.hackerGreen : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(color: AppColors.hackerGreen),
          cursorColor: AppColors.hackerGreen,
          decoration: InputDecoration(
            hintText: saved ? 'Yeni anahtarla değiştir...' : 'API anahtarını yapıştır...',
            hintStyle: const TextStyle(color: Colors.white54),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.hackerGreen),
              borderRadius: BorderRadius.zero,
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.hackerGreen, width: 2),
              borderRadius: BorderRadius.zero,
            ),
            filled: true,
            fillColor: Colors.black,
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(
              onPressed: _save,
              child: const Text(
                'KAYDET',
                style: TextStyle(color: AppColors.hackerGreen),
              ),
            ),
            if (saved)
              TextButton(
                onPressed: _delete,
                child: const Text(
                  'SİL',
                  style: TextStyle(color: AppColors.errorRed),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
