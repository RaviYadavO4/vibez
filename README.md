<div align="center">

  <img src="screenshots/vibez_banner.png" alt="VIBEZ Banner"  width="100%" style="border-radius: 16px;"  />

  <h1>🎵 VIBEZ — Next-Gen Modular Music Streaming App</h1>

  <p>
    <strong>Feel The Beat.</strong> A high-precision, glassmorphic Flutter music streaming & offline MP3 player engineered with <strong>Multi-Module Clean Architecture</strong>, <strong>Riverpod</strong>, <strong>Dio</strong>, and <strong>GoRouter</strong>.
  </p>

  <p>
  <a href="https://github.com/RaviYadavO4/vibez/actions/workflows/ci.yml">
  <img src="https://github.com/RaviYadavO4/vibez/actions/workflows/ci.yml/badge.svg" alt="VIBEZ Multi-Module CI/CD" />
</a>
<a href="https://github.com/RaviYadavO4/vibez/releases/latest">
  <img src="https://img.shields.io/github/v/release/RaviYadavO4/vibez" alt="Latest Release" />
</a>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Architecture-Clean%20%2F%20Modular-0052CC" alt="Architecture" />
  <img src="https://img.shields.io/badge/State%20Management-Riverpod-0088CC?logo=flutter&logoColor=white" alt="State Management" />
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License" />
</p>

 <br />

<a href="https://github.com/RaviYadavO4/vibez/releases/latest">
  <img src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F_Download_Android_APK-v1.0.0-FF5722?style=for-the-badge&logo=android&logoColor=white" alt="Download Android APK" />
</a>

</div>

---

## ✨ Key Features

* **🎧 Decentralized High-Bitrate Streaming (`Audius v1`):** Instant access to trending tracks, curated playlists, top creators, and mood-based discovery via `Dio`.
* **🧊 3D/4D Perspective Cube Swipe & Hero Morphs:** Smooth 3D perspective box rotation when swiping between songs, paired with seamless `Hero` artwork transitions.
* **💿 Spinning Vinyl MiniPlayer:** Floating glassmorphic pill with live rotating album art, animated equalizer bars, dynamic album color glow (`palette_generator`), and horizontal swipe gestures.
* **🎛️ Pro Audio Engine (`just_audio`):**
  * **5-Band Hardware Equalizer** (`AndroidEqualizer`) with instant presets.
  * **Speed, Pitch & Vibe Modes** (`Slowed 🌙`, `Normal`, `Sped Up ⚡`).
  * **Smooth Crossfade** (`3s`, `5s`, `8s`) & **Fade-Out Sleep Timer**.
  * **Lock-Screen & Notification Media Controls** (`just_audio_background`).
* **📝 Real-Time Synced Lyrics (`LRCLIB`):** Interactive `.lrc` timestamped lyrics—tap any line to seek directly to that moment.
* **📱 Smart Offline MP3 Scanner & Disk Cache:** Scans device storage (`on_audio_query`) with embedded album cover extraction and caches streamed tracks offline.
* **🎙️ Voice Search & Custom Playlists:** Hands-free speech-to-text search, custom playlist creation with 2×2 collage covers, swipe-to-delete undo, and listening stats.

---

## 📱 App Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center"><strong>Animated Splash</strong></td>
      <td align="center"><strong>Home Discovery</strong></td>
      <td align="center"><strong>Voice & Mood Search</strong></td>
    </tr>
    <tr>
      <td><img src="screenshots/splash.png" width="220" alt="Splash Screen" style="border-radius: 16px;"/></td>
      <td><img src="screenshots/home.png" width="220" alt="Home Screen" style="border-radius: 16px;" /></td>
      <td><img src="screenshots/search.png" width="220" alt="Search Screen" style="border-radius: 16px;" /></td>
    </tr>
    <tr>
      <td align="center"><strong>3D Cube Full Player</strong></td>
      <td align="center"><strong>4-Tab Smart Library</strong></td>
      <td align="center"><strong>Audio Tools & EQ</strong></td>
    </tr>
    <tr>
      <td><img src="screenshots/player.png" width="220" alt="Player Screen" style="border-radius: 16px;" /></td>
      <td><img src="screenshots/library.png" width="220" alt="Library Screen" style="border-radius: 16px;" /></td>
      <td><img src="screenshots/equalizer.png" width="220" alt="Equalizer & Lyrics" style="border-radius: 16px;" /></td>
    </tr>

  </table>
</div>
---

## 🏗️ Multi-Module Clean Architecture

VIBEZ is strictly decoupled into **5 independent local Dart/Flutter packages** under `packages/` and a **Feature-First Application Shell** under `vibez/`:

```mermaid
graph TD
    App[📱 vibez App Shell - GoRouter & Riverpod] --> Audio[🎛️ packages/audio_engine]
    App --> UI[🎨 packages/design_system]
    App --> Data[📡 packages/data]
    App --> Domain[🧠 packages/domain]
    Audio --> Data
    Audio --> Domain
    Data --> Domain
    Data --> Core[⚙️ packages/core]
    UI --> Domain
```

### 📂 Complete Workspace Directory Tree

```text
🗂️ Vibez/
 ┣ 📜 README.md                                # 📖 Project Documentation
 ┣ 📜 LICENSE                                  # ⚖️ MIT License
 ┣ 📂 screenshots/                             # 📸 App Preview Screenshots
 ┣ 📂 packages/                                # 🧩 Independent Clean Architecture Modules
 ┃  ┣ 📦 core/                                 # ⚙️ Dio HTTP Client, Typed Failures & Riverpod DI
 ┃  ┣ 📦 domain/                               # 🧠 Immutable Entities, Repository Contracts & UseCases
 ┃  ┣ 📦 design_system/                        # 🎨 Dark Glassmorphic Theme, Tokens & Smart Artwork
 ┃  ┣ 📦 data/                                 # 📡 Audius v1 API, LRCLIB Lyrics, Disk Cache & MP3 Scanner
 ┃  ┗ 📦 audio_engine/                         # 🎛️ JustAudio, 5-Band EQ, Crossfade & Sleep Timer
 ┗ 📂 vibez/                                   # 📱 Main Android Application (com.dev.vibez)
    ┣ 📜 pubspec.yaml                          # 📦 App Dependencies, Launcher Icons & Native Splash
    ┗ 📂 lib/
       ┣ 🚀 main.dart                          # ⚡ ProviderScope & AudioService Initialization
       ┣ 📂 core/
       ┃  ┣ 🎯 core_app.dart                   # 🚪 Core Barrel Export
       ┃  ┣ 🧩 extensions/app_extensions.dart  # 🛠️ Context Navigation, SnackBar & Duration Helpers
       ┃  ┗ 🧭 router/
       ┃     ┣ 🗺️ app_routes.dart              # 🏷️ Typed Route Constants
       ┃     ┗ 🚦 app_router.dart              # 🔀 GoRouter StatefulShellRoute & Hero Transitions
       ┣ 📂 providers/
       ┃  ┗ ⚡ vibez_state_providers.dart      # 🔄 Playlists, Favorites, Stats & Local MP3 Notifiers
       ┣ 📂 shared/
       ┃  ┣ 🎯 shared_widgets.dart             # 🚪 Shared Widgets Barrel Export
       ┃  ┗ 📂 widgets/                        # 🧱 VibezSectionHeader & VibezCircleIconButton
       ┗ 📂 features/
          ┣ 🎯 features.dart                   # 🚪 Features Barrel Export
          ┣ ✨ splash/                         # 🌟 Animated Pulse Rings & Native Splash
          ┣ 🛸 shell/                          # 💿 Persistent GlassBottomNav & Spinning Vinyl MiniPlayer
          ┣ 🏠 home/                           # 🔥 Discovery Feed, Mood Chips & Playlists Carousel
          ┣ 🔍 search/                         # 🎙️ Voice Search, Categories & Top Creators
          ┣ 📚 library/                        # 📊 4-Tab Library, Stats, Cache Manager & Device MP3s
          ┣ 🎵 player/                         # 🧊 3D Cube Player, Ambient Glow, Lyrics, EQ & Speed
          ┣ 📀 detail/                         # 🎤 Artist & Curated Playlist Detail View
          ┗ 🎶 playlist/                       # 📑 Custom User Playlist View with Swipe-to-Remove
```

---

## 🚀 Getting Started

### Prerequisites
* **Flutter SDK:** `>=3.10.0`
* **Dart SDK:** `>=3.6.0`
* **Android Studio / VS Code** with Android SDK 37 & JDK 17

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/RaviYadavO4/vibez.git
cd vibez

# 2. Fetch dependencies across all local packages
for dir in packages/*; do (cd "\$dir" && flutter pub get); done

# 3. Fetch main app dependencies & run
cd vibez
flutter pub get
flutter run
```

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

<div align="center">
  <p>Crafted with ❤️ and Clean Architecture by <strong>Ravi Yadav</strong></p>
</div>
