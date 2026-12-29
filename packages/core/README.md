# ⚙️ `core` — Shared Infrastructure & Network Engine

<p>
  <img src="https://img.shields.io/badge/Module-Networking-5C6BC0" alt="Module"/>
  <img src="https://img.shields.io/badge/Dio-HTTP%20Client-02569B?logo=dart&logoColor=white" alt="Dio"/>
  <img src="https://img.shields.io/badge/Riverpod-State%20Management-0088CC?logo=flutter&logoColor=white" alt="Riverpod"/>
</p>

The foundational layer of **VIBEZ** providing shared networking clients, typed error handling, and dependency injection exports across all packages.

---

## 📂 Package Structure

```text
📦 packages/core/
 ┣ 📜 pubspec.yaml                  # 📦 Core dependencies (dio, flutter_riverpod)
 ┗ 📂 lib/
    ┣ 🎯 core.dart                  # 🚪 Umbrella Barrel Export
    ┣ ⚡ core_providers.dart        # 🔌 Global DioClient Riverpod Provider
    ┗ 📂 src/
       ┣ 🌐 dio_client.dart         # 🚀 Pre-configured Dio HTTP Client & Timeouts
       ┗ 🛡️ failures.dart           # ⚠️ Typed Failure Classes (NetworkFailure, CacheFailure)
```

---

## ✨ Key Responsibilities
* **🌐 Resilient Networking (`DioClient`):** Configured with connect/receive timeouts and clean JSON response handling.
* **🛡️ Typed Error Handling (`Failure`):** Standardizes network, server, and cache exceptions into clean domain-safe failure types.
* **🚪 Unified Barrel Export:** Re-exports `dio`, `flutter_riverpod`, and `legacy.dart` so downstream modules only need `import 'package:core/core.dart';`.
