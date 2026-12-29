# 🎨 `design_system` — Glassmorphic UI Tokens & Reusable Widgets

<p>
  <img src="https://img.shields.io/badge/Design%20System-Tokens%20%26%20UI-blueviolet" alt="Design System"/>
  <img src="https://img.shields.io/badge/Theme-Light%20%26%20Dark-teal" alt="Theme"/>
  <img src="https://img.shields.io/badge/Artwork-Custom%20Assets-ff69b4" alt="Artwork"/>
</p>

The visual DNA of **VIBEZ**. Houses color tokens, radial ambient glow backgrounds, glassmorphic decoration extensions, shimmer loaders, and smart online/offline artwork widgets.

---

## 📂 Package Structure

```text
📦 packages/design_system/
 ┣ 📜 pubspec.yaml                       # 📦 palette_generator, on_audio_query, domain
 ┗ 📂 lib/
    ┣ 🎯 design_system.dart              # 🚪 Umbrella Barrel Export
    ┗ 📂 src/
       ┣ 📂 theme/
       ┃  ┣ 🎨 app_tokens.dart           # 🌈 AppColors, AppGradients & AppRadius
       ┃  ┣ 🖌️ app_theme.dart            # 🌑 Dark Material 3 ThemeData
       ┃  ┗ ✨ theme_extensions.dart     # 🧊 context.glassBox() & context.accentGlowBox()
       ┗ 📂 widgets/
          ┣ 🌌 app_background.dart       # 🔆 Radial Ambient Glow Container
          ┣ 🖼️ track_artwork_widget.dart # 💿 Smart Online + Embedded MP3 Artwork Loader
          ┣ 🎵 track_tile.dart           # 📋 Standard Track Row with Hero Tag
          ┣ 🧩 track_tile_widgets.dart   # ⏱️ Duration Formatter & Fallback Art Helpers
          ┣ ✨ home_shimmer_skeleton.dart # ⏳ Animated Home Feed Skeleton Loader
          ┣ 💫 tracks_shimmer_list.dart  # ⏳ Animated Search & Detail Skeleton Loader
          ┗ 🫧 animated_empty_tracks.dart # ⭕ Pulsing Wave Ring Empty State Widget
```

---

## ✨ Key Highlights
* **💿 Hybrid Artwork Engine (`TrackArtworkWidget`):** Automatically renders `Image.network` for streaming tracks and `QueryArtworkWidget` for embedded local MP3 album covers.
* **🧊 Glassmorphic Extensions:** Instant access to `context.glassBox()` and `context.accentGlowBox()` across the entire app.
