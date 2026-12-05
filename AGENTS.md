# Aucyre — instruksi repo

## Sekilas
- Aplikasi Flutter **Android-only**. Entrypoint: `lib/main.dart` (shell + navbar); halaman tab di `lib/pages/`, widget reusable di `lib/widgets/`; belum ada folder `test/`.
- Navbar memakai `GlassScaffold` + `GlassTabBar.bottom` dari `liquid_glass_widgets`; `main()` wajib memanggil `LiquidGlassWidgets.initialize()` lalu `LiquidGlassWidgets.wrap(child: ...)`. `verticalPadding: 12` menurunkan bar. `GlassTabBar` berada di luar ancestor `Material`, sehingga `DefaultTextStyle` root dari `MaterialApp` (`_errorTextStyle`: double underline kuning) ikut ter-merge ke `Text` label. Wajib set `selectedLabelStyle`/`unselectedLabelStyle` dengan `decoration: TextDecoration.none`; mengubah quality/magnification tidak menyembuhkan ini.
- `GlassScaffold` **bukan** ancestor `Material`, dan body-nya `Positioned.fill` (mulai y=0) sementara app bar dilukis di atasnya. Setiap halaman dibungkus `_Page` di `main.dart`: `Material(type: MaterialType.transparency)` + `SafeArea(bottom: false)` + `Padding(top: 44)`. Tanpa itu `TextField`/`ListTile` error "No Material widget found" dan kolom search tertutup app bar (tidak bisa ditekan).
- `pubspec.yaml`: Dart SDK `^3.14.2`, dependencies `material_ui` (**1.12.0**), `liquid_glass_widgets` (**1.25.2**, wajib di `dependencies` karena diimpor dari `lib/`), `flutter_bloc` (**9.1.2**), dev `flutter_lints`.
- File UI mengimpor `package:material_ui/material_ui.dart`, **bukan** `package:flutter/material.dart`. Ikuti pola ini untuk file UI baru.
- Android: namespace/applicationId `com.alisanooralya.aucyre`, Java 17, AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0. JitPack ditambahkan di `android/build.gradle.kts` untuk NewPipeExtractor.
- Search: `lib/features/search/` (model sealed, repository MethodChannel, Bloc) + `lib/pages/search_page.dart`. Channel `com.alisanooralya.aucyre/search`, method `search` dengan argumen `query` dan `nextPage?`. Bridge Kotlin: `OkHttpDownloader.kt` + `SearchHandler.kt`; `NewPipe.init` dipanggil sekali via `ExtractorBridge`. Sebelum `getInitialPage()` wajib `extractor.fetchPage()` — `initialData` diisi di `onFetchPage()`, kalau tidak `NullPointerException` muncul sebagai "Extraction failed".
- Player: method `getStreamInfo(url)` di channel yang sama, ditangani `StreamInfoHandler.kt`. Dart: `lib/features/player/` (model, repository, selector, Bloc) + `lib/pages/player_page.dart`. Tap `SearchVideo` membuka player. Detail di bawah video: judul/deskripsi expandable, info views/tanggal/like, uploader, related items. `InfoItemMapper.kt` dipakai bareng `SearchHandler` dan `StreamInfoHandler` agar format video/channel/playlist identik. Tap video related mengganti video di halaman yang sama lewat `PlayerStarted(url)` (tanpa route baru); tap channel/playlist/baris uploader → `ChannelPlaceholderPage`. Set `PlaylistMode.none` sebelum `open()` dan pause saat `stream.completed` agar video-only tidak loop tanpa external audio track.
- `media_kit`: wajib `MediaKit.ensureInitialized()` sebelum `runApp()`. Video + audio terpisah: `player.open(Media(videoUrl))` lalu `player.setAudioTrack(AudioTrack.uri(audioUrl, ...))`. `media_kit_libs_video` saja (jangan dicampur libs audio). `INTERNET` permission ada di AndroidManifest main. Layar terjaga dengan `WakelockPlus.toggle(enable: playing)`.
- Pemilihan stream: video-only ≤1080p dengan codec AVC/H264 lebih dulu, dipasangkan audio AVC/AAC/opus terbaik; kalau tidak tersedia atau gagal, fallback ke progressive terbaik.
- Karena minSdk 31 (< 33), NewPipeExtractor butuh `coreLibraryDesugaring` dengan artefak `desugar_jdk_libs_nio`. minSdk sengaja tidak dinaikkan.
- Channel: `lib/features/channel/` (model, repository, Bloc) + `lib/pages/channel_page.dart`. Method Android `getChannelInfo(url)` dan `getChannelVideos(url, nextPage?)` di `ChannelHandler.kt`, token `Page` lewat `PageToken.kt` (dipakai search juga). Tab videos dicari dari `ChannelInfo.getTabs()` + `ChannelTabs.VIDEOS`; halaman awal dari `ChannelTabInfo.getInfo`, lanjutan dari `getMoreItems`.
- `SearchResultTile` di `lib/widgets/` dipakai ulang oleh search dan channel. Tap `SearchChannel` di search dan tap uploader di player membuka `ChannelPage`; `ChannelPlaceholderPage` sudah dihapus. Tap video di channel → `PlayerPage` baru.
- Scope: search + player + channel dasar; belum ada tab playlist/shorts/live/about, subscribe, sorting, quality manual, fullscreen, PiP, background play, download, komentar, atau trending.
- `compileSdk = 37`, `targetSdk = 36`, `minSdk = 31` ditulis eksplisit di `android/app/build.gradle.kts` — jangan mengira mengikuti default Flutter.
- Launcher icon berupa PNG di `android/app/src/main/res/mipmap-*/ic_launcher.png` (legacy mipmap saja, belum ada adaptive icon).

## Perintah & verifikasi
- Flutter tidak terpasang di Termux: jalankan analyzer dan build **hanya lewat workflow GitHub**, bukan di lokal. Urutan di CI: `flutter pub get` → `flutter analyze` → `flutter build apk --debug` (belum ada tes).
- `analysis_options.yaml` memakai `flutter_lints` dan mengecualikan `build/**` serta `android/**` dari analyzer.
- Build butuh platform SDK **android-37.0** dan build-tools **37.0.0**. SDK Manager memasang folder `platforms/android-37.0`, sedangkan AGP mencari hash `android-37`; workflow membuat symlink `android-37 → android-37.0` setelah instalasi.
- `android/gradlew`, `gradlew.bat`, `gradle-wrapper.jar` sengaja di-gitignore; Flutter mengembalikannya saat `flutter build`. Jangan di-commit ulang.
- `android/local.properties` juga di-gitignore dan di workspace ini berisi path usang (`/root/development/flutter`); `flutter` tidak ada di PATH dan Android SDK tidak terpasang. Verifikasi lewat CI.
- CI: `.github/workflows/build-apk.yml` berjalan pada push/PR ke `main` dan `workflow_dispatch`. Input manual: `build_type` (`release`/`debug`) dan `abi` (`arm64`/`arm32`/`universal`). Default push/PR: **release + ARM64**. Build: `flutter pub get` → `flutter analyze` → `flutter build apk --<type> [flag ABI]`. Artifact: `aucyre-<type>-<abi>`, file `build/app/outputs/flutter-apk/app-<type>.apk`. Versi Flutter belum di-pin (stable terbaru).
- Env `ABI` juga dibaca `android/app/build.gradle.kts` sebagai `abiFilters` (`arm64`→`arm64-v8a`, `arm32`→`armeabi-v7a`, `universal`/lokal→tanpa filter). **Wajib `abiFilters.clear()` sebelum `add()`**: Flutter 3.35+ mengisi default `armeabi-v7a`, `arm64-v8a`, `x86_64` lebih awal, jadi `+=` saja tidak membuang native lib plugin (mis. `libmpv.so`) dari ABI lain. `--target-platform` tidak memfilter JNI dependency.
- Identitas tanda tangan debug dijaga oleh secret repo `DEBUG_KEYSTORE_BASE64` dan `DEBUG_KEYSTORE_ALIAS`, ditulis ke `~/.android/debug.keystore` sebelum build. Password debug `android` ditulis literal di workflow (bukan secret, agar tidak menyensor log). PR dari fork melewati langkah restore karena tidak bisa membaca secret.
- AGP bisa mengabaikan `~/.android/debug.keystore` dan membuat sertifikat debug ephemeral. `android/app/build.gradle.kts` kini mengikat `signingConfigs.debug` eksplisit ke file itu (`storeType = "PKCS12"`, alias `androiddebugkey`, password `android`) bila file ada. Setelah pindah ke kunci stabil, install pertama tetap butuh uninstall sekali karena perangkat masih punya APK bertanda tangan ephemeral.
- Build release memakai `~/.android/aucyre-release.jks` (PKCS12, alias `aucyre`) dari secret `RELEASE_KEYSTORE_BASE64`; password ada di `RELEASE_KEYSTORE_PASSWORD`. Alias sengaja literal di workflow/Gradle karena kata `aucyre` sebagai secret akan menyensor seluruh log. Tanpa `RELEASE_KEYSTORE_PATH`, release fallback ke signing debug.

## Ukuran & struktur widget
- **Soft limit 300 baris:** file UI idealnya 250–350 baris, maksimal 400. Jangan memecah file hanya karena *prop drilling*.
- **Method `build()`:** maksimal 80–100 baris; jika lebih, pecah menjadi class `StatelessWidget`/`StatefulWidget` baru.
- **Pengecualian batas 300 baris:** file generated (`*.g.dart`, `*.freezed.dart`), konfigurasi tema (`ThemeData`), routing terpusat, lokalisasi, dan data model.
- **Gunakan widget class, bukan helper method:** `class _NamaWidget extends StatelessWidget` dengan constructor `const` jika memungkinkan, bukan `Widget _buildNamaWidget()`.
- **Co-location:** widget privat (`_Prefix`) yang hanya dipakai di satu halaman tetap di file yang sama selama total < 400 baris.
- **Pindah ke `widgets/` hanya jika** dipakai ulang di halaman lain, punya state/animasi kompleks, atau file utama > 400 baris.

## Pemisahan UI & logic
- File widget hanya untuk tampilan dan meneruskan event. API call, validasi kompleks, dan manipulasi state pindah ke layer state management (Bloc/Riverpod/Provider/Controller).
- Pasang state listener/consumer sedekat mungkin dengan widget yang membutuhkan data.

## Commit
- Riwayat memakai Conventional Commits; body commit berisi action line `intent`, `decision`, `rejected`, `constraint`, atau `learned` untuk konteks yang tidak terlihat dari diff.
