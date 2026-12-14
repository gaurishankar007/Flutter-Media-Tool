# Media Engine

> Status: implemented on Android, iOS, macOS, Windows and Linux (not yet tested on real devices; Windows and Linux are built only in CI so far). Files: `lib/data/services/platform/media_engine/`.

`MediaEngine` is the one Dart interface over yt-dlp (download) and ffmpeg (process, convert, read local files). The UI and repositories never know which platform they're on.

## Interface

```dart
abstract interface class MediaEngine {
  /// Unpacks / prepares yt-dlp, Python and ffmpeg. Returns the yt-dlp version and ffmpeg's video encoders.
  FutureData<EngineInfo> init();

  /// Runs `yt-dlp -J` (args from YtDlpArgsBuilder.probe / probeList) and returns the decoded JSON.
  FutureData<JsonMap> probe(List<String> args);

  /// Runs yt-dlp for jobId. The stream ends after its last event.
  Stream<EngineEvent> download(String jobId, List<String> args);

  /// Runs ffmpeg for jobId. The stream ends after its last event.
  Stream<EngineEvent> ffmpeg(String jobId, List<String> args);

  Future<void> cancel(String jobId);

  /// Updates yt-dlp in place and returns the version after the update.
  FutureData<String> updateYtDlp();
}
```

`EngineEvent` is sealed: `EngineLine(text)` (one stdout line), `EngineDone`, `EngineFailed(output)` (the tail of stderr, at most 4000 characters) and `EngineCancelled`. Each job's stream ends after its first non-line event.

The **commands are built once in Dart** (`YtDlpArgsBuilder`, `FfmpegCommandBuilder` in `media_engine/builders/`), so presets, file names and quality rules are identical on every platform. Each platform engine only knows how to *run* yt-dlp and ffmpeg. There is no separate `probeFile`: local files are read with `ffmpeg -i` (see [Reading Local Files](#reading-local-files)).

| Platform | Dart class | How it runs |
| --- | --- | --- |
| Android | `AndroidMediaEngine` | Pigeon `MediaEngineHostApi` + `MediaEngineEventsApi` → Kotlin (youtubedl-android) |
| iOS | `AndroidMediaEngine` (same class) | The same Pigeon API → Swift `IosMediaEngine`: embedded CPython running yt-dlp's CLI entry point, FFmpegKit in-process |
| macOS, Windows, Linux | `DesktopMediaEngine` | `dart:io` `Process` running the bundled yt-dlp (`yt-dlp_macos`, `yt-dlp.exe`, `yt-dlp_linux`) and `ffmpeg`; per-OS paths, environment and process-tree kill in `DesktopEngineBinaries` |

The Pigeon bridge is identical on Android and iOS and both native sides emit the same stdout lines, so one Dart class serves both: it's registered with `@LazySingleton(as: MediaEngine, env: [PlatformEnv.android, PlatformEnv.ios])`. There is no `ios_media_engine.dart`.

```mermaid
flowchart LR
    R["MediaRepository / ConvertRepository"] --> B1["YtDlpArgsBuilder"]
    R --> B2["FfmpegCommandBuilder"]
    B1 & B2 -- "List<String> args" --> E["MediaEngine"]
    E --> A["AndroidMediaEngine<br/>(Pigeon → Kotlin, youtubedl-android)"]
    E --> I["AndroidMediaEngine on iOS<br/>(Pigeon → Swift → CPython yt-dlp, FFmpegKit)"]
    E --> M["DesktopMediaEngine on macOS, Windows, Linux<br/>(Process: bundled yt-dlp, ffmpeg)"]
```

## Probe

`YtDlpArgsBuilder.probe(url, cookiesPath:, browser:)`:

```
-J --no-playlist --no-warnings [--cookies <file> | --cookies-from-browser <browser>] URL
```

The engine returns the decoded JSON; `MediaRepositoryImpl.probe` builds the args, `ProbeResponseDto` keeps only what the app needs from the JSON, and `MediaInfoMapper` turns it into `MediaInfo`:

- **Quality options:** tiers 2160 / 1440 / 1080 / 720 / 480 / 360 by the format's short side (so portrait videos land in the right tier), plus **Best** first. Sizes come from the formats yt-dlp would download: direct HTTP(S) formats when there are any (YouTube also lists HLS copies whose bitrate is 2–4× higher, which once made every size far too big), and never the `-drc` audio copies. Each option has two sizes (`filesize`, else `filesize_approx`, else bitrate × duration): `sizeBytes` for the original codecs (the format yt-dlp's default sort prefers: taller, then higher fps, then AV1 > VP9 > HEVC > H.264, then bitrate, plus the best audio) and `iphoneSizeBytes` for iPhone-compatible output (the preferred H.264 format plus the best M4A audio; the original size when the tier has no H.264, because that file is re-encoded). The preview shows the one for the iPhone switch (`VideoOption.sizeFor`). Unknown size shows as "~". A clip below 360p still gets one option.
- **Audio:** 320 / 192 / 128 kbps MP3 (`AudioQuality`), size = duration × bitrate.
- **iPhone re-encode flag:** per option, `hasH264` says whether any format in that tier is H.264. When it isn't (YouTube VP9/AV1 above 1080p) and iPhone-compatible is on, the preview shows the re-encode hint and the download runs the iPhone re-encode afterwards.
- **Preview stream:** the best *progressive* format (video + audio) up to 720p and its `http_headers`, played with `video_player`. If none exists, the preview shows the thumbnail only.

## Download Args

`YtDlpArgsBuilder.download(request, workDir:, cookiesPath:, browser:)`:

```
--newline --no-playlist --no-mtime --no-warnings
--progress-template "download:[MD]%(progress.downloaded_bytes)s|%(progress.total_bytes)s|%(progress.total_bytes_estimate)s|%(progress.speed)s|%(progress.eta)s"
-o "<work>/<jobId>/media.%(ext)s"
-o "thumbnail:<work>/<jobId>/thumb.%(ext)s"
--write-thumbnail --convert-thumbnails jpg
[--cookies <file> | --cookies-from-browser <browser>]
<format args from ffmpeg_recipes.md>
URL
```

- There is no `--print after_move:filepath`. When yt-dlp exits successfully, `MediaRepositoryImpl` lists `work/<jobId>/`: `thumb.*` is the thumbnail and the **largest** other file (skipping `.part` / `.ytdl`) is the media. Dart then renames it from the title (`FilenameUtils`) and moves it into `downloads/` when it adds the Library row.
- **Length check.** `OutputLengthCheck` (`lib/data/repositories/helpers/`) reads the output's duration (`ffmpeg -i`, `FfmpegInfoParser`) and compares it with the expected one: the link's duration for downloads, the input's for the iPhone re-encode and conversions. Shorter than `expected - max(3 s, 2%)` counts as cut off. A cut-off download fails with `EngineMessages.downloadEndedEarly`; a cut-off ffmpeg output tries the next encoder in the list and, if none is left, fails with `EngineMessages.convertEndedEarly`. Unknown lengths are never treated as short.
- **Cookies, per site:** the site's own imported `cookies/<site>.txt` wins (`--cookies`). Without one, on the desktops only, the Settings browser choice adds `--cookies-from-browser safari|chrome|firefox`, and only when that browser is offered on this OS (`CookieBrowser.availableOn`: all three on macOS, Chrome and Firefox on Linux, Firefox on Windows). Cookies are never passed for other sites.
- **The desktops** prefix every yt-dlp call with `--ffmpeg-location <bin>` and, when `deno` is bundled, `--js-runtimes deno:<bin>/deno` (see [Desktop Engine](desktop_engine.md#running)).

## Progress

`DownloadProgressParser` (one per job) turns stdout lines into `JobProgress`:

| Source | Stage | Fields |
| --- | --- | --- |
| `[MD]` progress lines | `downloading` | downloaded, total (or estimate), speed, ETA → fraction |
| `[Merger]` / `[ExtractAudio]` | `processing` | step `merging` / `extractingAudio`, indeterminate |
| `[VideoRemuxer]`, `[VideoConvertor]`, `[EmbedThumbnail]`, `[Metadata]`, `[FixupM3u8]` | `processing` | step `finishing`, indeterminate |
| ffmpeg `-progress pipe:1` `out_time_us` vs the input's duration | `processing` | fraction (and ETA from `speed=`, `FfmpegProgressParser`) |
| Dart move + Library row | `saving` | indeterminate |

The speed shown is smoothed (each new reading counts 20 %), because yt-dlp's own reading swings several-fold between chunks; the ETA uses the same smoothed speed.

A video + audio download reports two downloads in a row. At each `[download] Destination:` line the parser banks the finished stream's bytes, and the fraction is measured against the larger of the probe's size estimate and the bytes seen so far, never going backwards.

Every platform delivers raw stdout lines (iOS included: the shim runs yt-dlp's CLI entry point, not progress-hook dicts), so this one parser serves every platform.

## Playlists and Channels

`YtDlpArgsBuilder.probeList(url, cookiesPath:, browser:)`:

```
-J --flat-playlist --no-warnings [--cookies <file> | --cookies-from-browser <browser>] URL
```

`MediaRepositoryImpl.probeList` runs it through the same `probe`. A flat listing doesn't open each video, so it has no formats or sizes, but it does have each entry's id, URL, title, `duration` (missing for most Shorts), `live_status` and thumbnails. `MediaListDto` reads it:

- A channel root returns one nested playlist per tab (Videos `/videos`, Live `/streams`, Shorts `/shorts`); entries are collected recursively and tagged with their tab (`ListTab`). A `/shorts/` entry URL always counts as a Short.
- Only YouTube videos are kept (`ie_key: Youtube`); upcoming and live-now streams are skipped, and duplicates (the same video in two tabs) are dropped.
- The cover is the channel's square avatar, else the playlist's largest thumbnail; each entry keeps its smallest thumbnail.

`MediaListMapper` turns it into `MediaInfo.entries` (`ListEntry` with a `ListCategory`: Shorts, Live streams, or a length bucket). See [Download](../features/download.md#playlists-and-channels).

Each chosen video is then a normal download with a height cap. Its formats were never probed, so the job has `checkCodec`: `MediaRepository.needsIphoneReencode(job, mediaPath)` reads the downloaded file with `ffmpeg -i` (`FfmpegInfoParser`) and re-encodes for iPhone only when the video codec isn't `h264` or `hevc`.

Probing a big channel is slow: about 6,200 videos took over 4 minutes in testing, one page of the channel at a time.

## Reading Local Files

The converter and the tools read imported files (through `LocalMediaReader`) with `FfmpegCommandBuilder.probe(path)` = `ffmpeg -hide_banner -i <file>`. With no output ffmpeg prints the input summary to stderr and exits with an error, so the result arrives as `EngineFailed(output)`. `FfmpegInfoParser` reads duration, the first video stream's codec and size (swapping width/height for a 90° rotation flag, ignoring cover art), and the first audio stream's codec and bitrate. No ffprobe is needed. See [Convert](../features/convert.md).

## Cancel

| Platform | How |
| --- | --- |
| Android | yt-dlp: `YoutubeDL.destroyProcessById(jobId)`; ffmpeg: the `Process` started for that job is destroyed |
| iOS | yt-dlp: the shim raises `JobCancelled` in the job's Python thread (`async_raise`); ffmpeg: the FFmpegKit session is cancelled |
| macOS, Linux | SIGTERM to the process and its whole child tree (`pgrep -P`), SIGKILL after 3 s |
| Windows | `taskkill /PID <pid> /T /F` (the whole tree) |

After a cancel (or any end of a job) the repository deletes `work/<jobId>/`.

## When the App Closes

Closing the app stops every lookup, download and conversion it started; nothing keeps running without it. yt-dlp (and the ffmpeg it starts) and ffmpeg run as child processes on Android and the desktops, so each platform ends the whole process tree natively when the app closes:

| Platform | When | How |
| --- | --- | --- |
| Android | The activity finishes (Back out of the app, or closed), or the app is swiped away from Recents while `DownloadService` runs (`onTaskRemoved`) | `ChildProcesses.stopAll()`: walks `/proc` for the app's descendants, stops them (SIGSTOP) so none can start a new child, then kills them all |
| iOS | — | Nothing to do: yt-dlp (CPython) and FFmpegKit run inside the app process |
| macOS | `NSApplication.willTerminateNotification` | `ChildProcesses.stopAll()` in `AppDelegate.swift`: the same freeze-then-kill over the process tree (`sysctl KERN_PROC_ALL`) |
| Windows | Always | At startup the app puts itself in a job object with `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE` (`main.cpp`); every child joins it, and Windows kills them all when the app exits, even after a crash |
| Linux | GApplication shutdown | `StopChildProcesses()` in `my_application.cc`: a `/proc` tree walk, SIGSTOP, then SIGKILL |

Leaving the app with Home on Android isn't closing it: downloads keep running there (with the foreground service). A force quit or crash on macOS or Linux can't run any code, so children may outlive it there. Closing the preview doesn't cancel a lookup that's already running; it finishes in the background and is ignored.

## Updates

Sites change and yt-dlp follows within days, so updating without a new app build is a core feature.

**Check:** `EngineReleaseService` asks GitHub for the latest stable release with `HEAD https://github.com/yt-dlp/yt-dlp/releases/latest` (redirects not followed) and reads the version from the `Location` header (`…/releases/tag/2026.12.12`). It doesn't use `api.github.com`, which allows only 60 anonymous requests an hour per IP and often returned 403 on shared mobile IPs, so updates were never offered. It's an anonymous request that sends nothing about the user. `MediaRepositoryImpl.checkForUpdate` compares the tag with the running version (yt-dlp versions are dates, compared part by part). `EngineStatusNotifier` runs the check after the engine starts, at most once a day and only when **Check on launch** is on; it never updates by itself.

**Update:**

| Platform | How |
| --- | --- |
| Android | `YoutubeDL.updateYoutubeDL(context, STABLE)` |
| iOS | Swift downloads the official `yt-dlp` zipapp (pure Python) to `Application Support/engine/yt-dlp.zip`, then the shim unloads yt-dlp and imports the new zip (falling back to the bundled one if it doesn't load) |
| macOS, Windows, Linux | `yt-dlp -U` on the writable copy in `<app support>/engine/` (`yt-dlp_macos`, `yt-dlp.exe`, `yt-dlp_linux`); the bundled binary may be read-only (signed macOS bundle, `Program Files`) |

Settings → Engine shows the current version, **Check for updates** and **Update**. See [Settings](../features/settings.md#engine).

## Concurrency

- **Downloads:** at most **2** run at once (`DownloadQueueNotifier._maxParallel`); more wait as `queued`.
- **ffmpeg:** one at a time. `FfmpegSlot` (a lazy singleton) is a FIFO lock shared by `ConvertRepositoryImpl.run` (video/audio conversions and compressions), `MediaToolRunner.run` (every GIF, video and image tool, including their one-frame steps) and `MediaRepositoryImpl._runFfmpeg` (the iPhone re-encode after a download and the TikTok slideshow video). PDF tools don't use ffmpeg and don't take it. Re-encodes are CPU and battery heavy, so they never run in parallel. Short ffmpeg calls (reading a local file, a thumbnail frame) don't take the slot. Image conversions (`flutter_image_compress`, or a one-frame ffmpeg run on Windows and Linux) don't take it either.
- **Encoder fallback:** the re-encode and compress commands are a list, one per encoder from `FfmpegCommandBuilder.iphoneEncoders` (hardware first, `libx264` last; Windows and Linux get `libx264` only); each runs only if the one before failed.

Per-platform details: [Android](android_engine.md), [iOS](ios_engine.md), [Desktop](desktop_engine.md) (macOS, Windows, Linux), [macOS](macos_engine.md).
