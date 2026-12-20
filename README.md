# 🛡️ Kashf OSINT

**Kashf OSINT**, ağ analizi ve siber tehdit istihbaratı sorgularını mobil platforma taşıyan açık kaynaklı bir **Siber İstihbarat** aracıdır.

![License](https://img.shields.io/badge/license-AGPL--3.0-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![CI](https://github.com/BalciAbdulkadir/kashf_osint/actions/workflows/ci.yml/badge.svg)

## ⚠️ LİSANS VE KULLANIM

Bu proje **GNU Affero General Public License v3.0 (AGPL-3.0)** ile lisanslanmıştır.

*   Yazılımı ticari kullanım dahil her amaçla kullanabilir, değiştirebilir ve dağıtabilirsiniz.
*   Değiştirilmiş bir sürümü dağıtırsanız **veya ağ üzerinden hizmet olarak sunarsanız**, o sürümün kaynak kodunu kullanıcılarınıza aynı lisansla açmak zorundasınız.
*   AGPL ticari kullanımı yasaklamaz, yalnızca kaynak kodun paylaşılmasını şart koşar.
*   **Üçüncü parti servisler:** ip-api.com'un ücretsiz katmanı ticari kullanıma kapalıdır. XposedOrNot'un ücretsiz API'si de gelir elde eden kullanıma kapalıdır ve kaynak gösterilmesini şart koşar. VirusTotal kendi kullanım şartlarına ve ücretli planlarına tabidir. Uygulamayı ticari amaçla kullanacaksanız bu şartlara ayrıca uymanız gerekir.
*   **Sorumlu kullanım:** Başkasına ait e-posta adreslerini yalnızca açık izinle ya da meşru bir güvenlik amacıyla sorgulayın.

## 🚀 Özellikler

*   **🌐 Target Recon:** Bir IP adresi veya alan adı için ülke, şehir ve ISP bilgisini **ip-api.com** üzerinden getirir. API anahtarı gerektirmez.
*   **🔒 Threat Intel (XposedOrNot):** Bir e-posta adresinin bilinen veri sızıntılarında yer alıp almadığını **[XposedOrNot](https://xposedornot.com)** ile kontrol eder. Ücretsizdir, API anahtarı gerektirmez; IP başına saatte 25, günde 100 sorgu sınırı vardır.
*   **🦠 Malware Scan (VirusTotal):** Bir URL'in veya alan adının **VirusTotal** itibar raporunu getirir; sonucu zararlı, şüpheli, temiz ya da kayıt yok olarak ayırır. VirusTotal'in daha önce hiç görmediği URL'leri analize gönderir.
*   **📁 History Vault:** Sorguları **Isar** ile cihazın yerel diskinde saklar, internet yokken de görüntülenebilir. Kayıtlar **şifrelenmez**; Geçmiş ekranından tek dokunuşla silinebilir.
*   **🔑 Ayarlar:** API anahtarları uygulamanın içine gömülmez. Kullanıcı kendisi girer, anahtarlar cihazın güvenli deposunda (Android Keystore / iOS Keychain) saklanır.

## 🏗️ Teknik Mimari

Proje **Feature-First Clean Architecture** düzeninde:

*   **Core:** Ağ (Dio), depolama (Isar), güvenli anahtar deposu ve hata yönetimi (`Failure`).
*   **Features:** `target_recon`, `threat_intel`, `audit_vault` ve `settings`. Modüller arasındaki tek bağ, sorgu sonuçlarının geçmişe yazılmasıdır.
    *   **Data:** DTO'lar, uzak veri kaynakları ve repository implementasyonları.
    *   **Domain:** Entity'ler ve repository arayüzleri; depolama ya da ağ kütüphanelerine bağımlı değildir.
    *   **Presentation:** Riverpod Notifier'lar. Repository'ler provider olarak enjekte edilir, testlerde override edilebilir.

## 🛠️ Kullanılan Teknolojiler

*   **Framework:** Flutter (Android ve iOS)
*   **State Management:** Flutter Riverpod (generator destekli)
*   **Networking:** Dio (HTTP 429 hatasını okunabilir mesaja çeviren interceptor ile)
*   **Database:** Isar 3 (yerel kalıcılık)
*   **Secrets:** flutter_secure_storage
*   **Typography:** JetBrains Mono, uygulamanın içine gömülü (OFL lisanslı, bkz. `assets/fonts/OFL.txt`)

## ⚙️ Kurulum ve Başlatma

1.  **Projeyi klonlayın:**
    ```bash
    git clone https://github.com/BalciAbdulkadir/kashf_osint.git
    cd kashf_osint
    ```

2.  **Bağımlılıkları yükleyin:**
    ```bash
    flutter pub get
    ```

3.  **Uygulamayı çalıştırın:**
    ```bash
    flutter run
    ```

4.  **API anahtarlarını girin:** Uygulamadaki **Ayarlar** sekmesine VirusTotal anahtarınızı yapıştırın. Recon (ip-api.com) ve sızıntı taraması (XposedOrNot) anahtarsız çalışır.

5.  **Analiz ve testler:**
    ```bash
    flutter analyze && flutter test
    ```

Üretilen dosyalar (`*.g.dart`) repoda bulunur. Isar koleksiyonlarını veya `@riverpod` sınıflarını değiştirirseniz yeniden üretin:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 🛡️ Güvenlik ve Gizlilik

*   Kashf'ın kendine ait bir sunucusu yoktur; sorgu geçmişi yalnızca sizin cihazınızda tutulur.
*   **Ancak her sorgu, cevabı veren üçüncü parti servise gider:** IP adresleri ve alan adları ip-api.com'a, e-postalar XposedOrNot'a, URL'ler ve alan adları VirusTotal'e. VirusTotal'e gönderilen URL'ler VirusTotal'in diğer kullanıcılarına görünür hale gelebilir; gizli veya özel URL'leri taramayın.
*   ip-api.com'un ücretsiz katmanı yalnızca HTTP sunduğu için şifresiz bağlantıya sadece bu alan adı için izin verilir. Diğer tüm trafik HTTPS zorunludur.
*   API anahtarları uygulama paketine gömülmez, cihazın güvenli deposunda tutulur.
*   Yerel geçmiş veritabanı şifreli **değildir**.

------

# ENGLISH

# 🛡️ Kashf OSINT

**Kashf OSINT** is an open-source **Cyber Intelligence** tool that brings network analysis and cyber threat intelligence lookups to mobile platforms.

## ⚠️ LICENSE AND USAGE

This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)**.

* You may use, modify and distribute it for any purpose, including commercial use.
* If you distribute a modified version **or offer it to users over a network**, you must make that version's source code available to them under the same license.
* The AGPL does not forbid commercial use; it only requires sharing the source.
* **Third-party services:** ip-api.com's free tier is non-commercial only. XposedOrNot's free API also excludes revenue-earning use and requires attribution. VirusTotal has its own terms and paid plans. Commercial use of the app must also comply with those terms.
* **Responsible use:** Only look up email addresses you own, have explicit permission for, or have a legitimate security reason to check.

## 🚀 Features

* **🌐 Target Recon:** Fetches country, city and ISP for an IP address or domain via **ip-api.com**. No API key needed.
* **🔒 Threat Intel (XposedOrNot):** Checks whether an email address appears in known data breaches via **[XposedOrNot](https://xposedornot.com)**. Free, no API key needed; limited to 25 lookups per hour and 100 per day per IP.
* **🦠 Malware Scan (VirusTotal):** Fetches the **VirusTotal** reputation report for a URL or domain and classifies it as malicious, suspicious, clean or no record. URLs VirusTotal has never seen are submitted for analysis.
* **📁 History Vault:** Stores queries on the device with **Isar**, viewable offline. Records are **not encrypted** and can be wiped from the History screen.
* **🔑 Settings:** API keys are not bundled into the app. The user enters them, and they are kept in the device's secure storage (Android Keystore / iOS Keychain).

## 🏗️ Technical Architecture

The project follows a **Feature-First Clean Architecture** layout:

* **Core:** Networking (Dio), storage (Isar), secure key storage and error handling (`Failure`).
* **Features:** `target_recon`, `threat_intel`, `audit_vault` and `settings`. The only cross-module link is writing query results to history.
    * **Data:** DTOs, remote data sources and repository implementations.
    * **Domain:** Entities and repository interfaces, with no dependency on storage or networking libraries.
    * **Presentation:** Riverpod Notifiers. Repositories are injected as providers and can be overridden in tests.

## 🛠️ Technologies Used

* **Framework:** Flutter (Android and iOS)
* **State Management:** Flutter Riverpod (with generator support)
* **Networking:** Dio (with an interceptor that turns HTTP 429 into a readable error)
* **Database:** Isar 3 (local persistence)
* **Secrets:** flutter_secure_storage
* **Typography:** JetBrains Mono, bundled with the app (OFL, see `assets/fonts/OFL.txt`)

## ⚙️ Installation and Setup

1.  **Clone the project:**
    ```bash
    git clone https://github.com/BalciAbdulkadir/kashf_osint.git
    cd kashf_osint
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the app:**
    ```bash
    flutter run
    ```

4.  **Enter API keys:** Paste your VirusTotal key in the app's **Settings** tab. Recon (ip-api.com) and the breach check (XposedOrNot) need no key.

5.  **Analyze and test:**
    ```bash
    flutter analyze && flutter test
    ```

Generated files (`*.g.dart`) are committed. If you change Isar collections or `@riverpod` classes, regenerate them:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 🛡️ Security and Privacy

* Kashf has no server of its own; query history stays on your device.
* **Every query does go to the third-party service that answers it:** IPs and domains to ip-api.com, emails to XposedOrNot, URLs and domains to VirusTotal. URLs submitted to VirusTotal can become visible to VirusTotal's other users; don't scan private URLs.
* ip-api.com's free tier is HTTP-only, so cleartext traffic is allowed for that single domain. All other traffic must use HTTPS.
* API keys are not bundled into the app; they live in the device's secure storage.
* The local history database is **not** encrypted.

---
**Developer:** [Abdülkadir Balcı](https://linkedin.com/in/abdülkadir-balcı)
