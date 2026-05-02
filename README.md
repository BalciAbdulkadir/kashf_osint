# 🛡️ Kashf OSINT - Ultimate Intelligence Tool

**Kashf OSINT**, modern ağ analizi ve siber tehdit istihbaratı süreçlerini mobil platforma taşıyan, yüksek performanslı ve gizlilik odaklı bir **Siber İstihbarat** aracıdır.[cite: 5]

![License](https://img.shields.io/badge/license-AGPL--3.0-blue)
![Flutter](https://img.shields.io/badge/Flutter-v3.10+-02569B?logo=flutter)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-success)

## ⚠️ YASAL UYARI VE LİSANS
Bu proje **GNU Affero General Public License v3.0 (AGPL-3.0)** ile lisanslanmıştır. 

*   **Kısıtlama:** Bu yazılımın herhangi bir parçasını kullanan, değiştiren veya ağ üzerinden hizmet olarak sunan herkes, kendi projesinin **tüm kaynak kodlarını** aynı lisansla (AGPL-3.0) halka açık bir şekilde paylaşmak **ZORUNDADIR**.
*   **Ticari Kullanım:** Kaynak kodlarını paylaşmadan bu projeyi ticari bir ürüne dönüştürmek kesinlikle yasaktır.

## 🚀 Özellikler

*   **🌐 Target Recon:** Herhangi bir IP adresi veya Domain üzerinden anlık coğrafi konum, ISP (İnternet Servis Sağlayıcı) ve ağ sahipliği bilgilerini toplar.[cite: 5]
*   **🔒 Threat Intel (HIBP):** E-posta adreslerinin global veri sızıntılarında (Breach) yer alıp almadığını **HaveIBeenPwned** entegrasyonu ile doğrular.[cite: 5] (Mevcut sürümde çalışmıyor)
*   **🦠 Malware Scan (VirusTotal):** Şüpheli URL ve alan adlarını dünyanın en büyük antivirüs motoru havuzu olan **VirusTotal** üzerinden tarar.[cite: 5]
*   **📁 History Vault:** Yapılan tüm sorguları **Isar NoSQL** veritabanı ile cihazın yerel diskinde şifreli ve asenkron olarak saklar; internet yokken bile geçmiş istihbarata erişim sağlar.[cite: 5]

## 🏗️ Teknik Mimari

Proje, sürdürülebilirlik ve test edilebilirlik için **Feature-First Clean Architecture** prensipleriyle inşa edilmiştir:[cite: 5]

*   **Core:** Ağ (Dio), Depolama (Isar) ve Hata Yönetimi gibi sistem omurgasını barındırır.[cite: 5]
*   **Features:** `target_recon`, `threat_intel` ve `audit_vault` modülleri birbirinden tamamen izole edilmiştir.[cite: 5]
    *   **Data:** DTO (Data Transfer Object) ve Repository implementasyonları.[cite: 5]
    *   **Domain:** Saf iş mantığı (Entities) ve Repository arayüzleri.[cite: 5]
    *   **Presentation:** Riverpod Notifier'lar ile reaktif UI yönetimi.[cite: 5]

## 🛠️ Kullanılan Teknolojiler

*   **Framework:** Flutter (Android & iOS)
*   **State Management:** Flutter Riverpod (Generator destekli)[cite: 5]
*   **Networking:** Dio (Custom Interceptors ile Rate-Limit korumalı)[cite: 5]
*   **Database:** Isar NoSQL (Yüksek performanslı yerel kalıcılık)[cite: 5]
*   **Typography:** JetBrains Mono (Terminal deneyimi için)[cite: 5]

## ⚙️ Kurulum ve Başlatma

1.  **Projeyi Klonlayın:**
    ```bash
    git clone [https://github.com/kullaniciadi/kashf_osint.git](https://github.com/kullaniciadi/kashf_osint.git)
    cd kashf_osint
    ```

2.  **Bağımlılıkları Yükleyin:**
    ```bash
    flutter pub get
    ```

3.  **API Anahtarlarını Yapılandırın:**
    *   `lib/core/network/api_constants.example.dart` dosyasının adını `api_constants.dart` olarak değiştirin.[cite: 5]
    *   Dosya içindeki `virusTotalApiKey` ve `haveIBeenPwnedApiKey` alanlarına kendi anahtarlarınızı girin.[cite: 5]

4.  **Kod Üretimini Başlatın (ÖNEMLİ):**
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
    *(Bu komut Isar şemalarını ve Riverpod dosyalarını oluşturur.)*[cite: 5]

5.  **Uygulamayı Çalıştırın:**
    ```bash
    flutter run
    ```

## 🛡️ Güvenlik ve Gizlilik

Bu proje **Sıfır-Bilgi (Zero-Knowledge)** felsefesiyle tasarlanmıştır. Kullanıcının yaptığı OSINT sorguları hiçbir merkezi sunucuya iletilmez; tüm sorgu geçmişi sadece kullanıcının kendi cihazında saklanır.[cite: 5]

------

# ENGLİSH

# 🛡️ Kashf OSINT - Ultimate Intelligence Tool

**Kashf OSINT** is a high-performance, privacy-focused **Cyber Intelligence** tool that brings modern network analysis and cyber threat intelligence processes to mobile platforms.

![License](https://img.shields.io/badge/license-AGPL--3.0-blue)
![Flutter](https://img.shields.io/badge/Flutter-v3.10+-02569B?logo=flutter)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-success)

## ⚠️ DISCLAIMER AND LICENSE
This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)**. 

* **Restriction:** Anyone who uses, modifies, or provides any part of this software as a service over a network **MUST** share the **entire source code** of their project publicly under the same license (AGPL-3.0).
* **Commercial Use:** Converting this project into a commercial product without sharing the source code is strictly prohibited.

## 🚀 Features

* **🌐 Target Recon:** Collects real-time geolocation, ISP (Internet Service Provider), and network ownership information via any IP address or domain.
* **🔒 Threat Intel (HIBP):** Verifies whether email addresses have been involved in global data breaches via **HaveIBeenPwned** integration. (Currently inactive in the current version)
* **🦠 Malware Scan (VirusTotal):** Scans suspicious URLs and domains through **VirusTotal**, the world's largest aggregator of antivirus engines.
* **📁 History Vault:** Stores all performed queries on the device's local disk asynchronously and encrypted using the **Isar NoSQL** database; provides access to past intelligence even without an internet connection.

## 🏗️ Technical Architecture

The project is built using **Feature-First Clean Architecture** principles for sustainability and testability:

* **Core:** Contains the system backbone, including Networking (Dio), Storage (Isar), and Error Management.
* **Features:** The `target_recon`, `threat_intel`, and `audit_vault` modules are completely isolated from each other.
    * **Data:** DTO (Data Transfer Object) and Repository implementations.
    * **Domain:** Pure business logic (Entities) and Repository interfaces.
    * **Presentation:** Reactive UI management using Riverpod Notifiers.

## 🛠️ Technologies Used

* **Framework:** Flutter (Android & iOS)
* **State Management:** Flutter Riverpod (with Generator support)
* **Networking:** Dio (Protected with Custom Interceptors for Rate-Limiting)
* **Database:** Isar NoSQL (High-performance local persistence)
* **Typography:** JetBrains Mono (For a terminal-like experience)

## ⚙️ Installation and Setup

1.  **Clone the Project:**
    ```bash
    git clone https://github.com/username/kashf_osint.git
    cd kashf_osint
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Configure API Keys:**
    * Rename `lib/core/network/api_constants.example.dart` to `api_constants.dart`.
    * Enter your own keys into the `virusTotalApiKey` and `haveIBeenPwnedApiKey` fields within the file.

4.  **Run Code Generation (IMPORTANT):**
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
    *(This command generates the Isar schemas and Riverpod files.)*

5.  **Run the Application:**
    ```bash
    flutter run
    ```

## 🛡️ Security and Privacy

This project is designed with a **Zero-Knowledge** philosophy. OSINT queries performed by the user are never transmitted to any central server; all query history is stored exclusively on the user's own device.

---
**Developer:** [Abdülkadir Balcı](https://linkedin.com/in/abdülkadir-balcı)
