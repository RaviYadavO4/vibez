# 🧠 `domain` — Pure Business Entities & UseCases

<p>
  <img src="https://img.shields.io/badge/Domain-Clean%20Architecture-0052CC" alt="Domain"/>
  <img src="https://img.shields.io/badge/Pure%20Dart-Zero%20Flutter%20Deps-0175C2?logo=dart&logoColor=white" alt="Pure Dart"/>
</p>

The framework-independent heart of **VIBEZ**. Contains immutable models, repository contracts, and single-responsibility UseCases with zero dependency on Flutter UI or external APIs.

---

## 📂 Package Structure

```text
📦 packages/domain/
 ┣ 📜 pubspec.yaml                  # 📦 Pure Dart/Flutter SDK configuration
 ┗ 📂 lib/
    ┣ 🎯 domain.dart                # 🚪 Umbrella Barrel Export
    ┗ 📂 src/
       ┣ 📂 entities/
       ┃  ┣ 🎵 track.dart           # 📀 Track Model (JSON serialization & stream metadata)
       ┃  ┣ 🎤 artist.dart          # 👤 Artist Profile Entity
       ┃  ┣ 📑 playlist.dart        # 🎶 CuratedPlaylist & UserPlaylist Models
       ┃  ┗ 📝 lyric_line.dart      # ⏱️ Timestamped LRC Lyric Line Model
       ┣ 📂 repositories/
       ┃  ┗ 📜 music_repository.dart # 🤝 Abstract Data Contract
       ┗ 📂 usecases/
          ┗ ⚡ music_usecases.dart  # 🎯 Trending, Search, Lyrics & Local Scan UseCases
```

---

## ✨ Key Responsibilities
* **📀 Immutable Entities:** Clean models (`Track`, `Artist`, `UserPlaylist`, `CuratedPlaylist`, `LyricLine`) shared seamlessly across Data, Audio Engine, and UI layers.
* **🤝 Dependency Inversion:** Defines `MusicRepository` so the UI never depends on Audius, LRCLIB, or OnAudioQuery implementations directly.
