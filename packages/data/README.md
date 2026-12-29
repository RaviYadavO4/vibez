# 📡 `data` — Audius API, LRCLIB Lyrics, Disk Cache & MP3 Scanner

<p>
  <img src="https://img.shields.io/badge/Data%20Layer-Ready-blue" alt="Data Layer"/>
  <img src="https://img.shields.io/badge/API-Active-brightgreen" alt="API"/>
  <img src="https://img.shields.io/badge/Offline-Supported-orange" alt="Offline"/>
</p>

Implements the `domain` repository contract by unifying **Audius v1 Music API**, **LRCLIB Synced Lyrics**, **Offline MP3 Disk Caching**, and **Android Device Audio Scanning**.

---

## 📂 Package Structure

```text
📦 packages/data/
 ┣ 📜 pubspec.yaml                          # 📦 path_provider, on_audio_query, permission_handler
 ┗ 📂 lib/
    ┣ 🎯 data.dart                          # 🚪 Umbrella Barrel Export
    ┗ 📂 src/
       ┣ 📂 datasources/
       ┃  ┣ 🌐 remote_music_datasource.dart # 🎧 Audius v1 Endpoints & LRC Lyrics Parser
       ┃  ┣ 📱 local_mp3_datasource.dart    # 🔍 Runtime Permissions & Device MP3 Query
       ┃  ┗ 💾 audio_disk_cache.dart        # 📥 Offline MP3 Caching & Cache Size Tracker
       ┣ 📂 repositories/
       ┃  ┗ 🔗 music_repository_impl.dart   # 🧩 Unified Remote + Local Repository Implementation
       ┗ 📂 di/
          ┗ 🔌 data_providers.dart          # ⚡ Riverpod Providers for DataSources & Repo
```

---

## ✨ Key Responsibilities
* **🎧 Decentralized Streaming (`Audius v1`):** Fetches trending tracks, curated playlists, artist profiles, and direct high-bitrate audio streams via `Dio`.
* **📝 Time-Synced Lyrics (`LRCLIB`):** Parses `.lrc` timestamps (`[mm:ss.xx]`) into interactive `LyricLine` objects.
* **📥 Smart Disk Cache:** Automatically caches streamed audio files locally for instant replay without re-downloading.
