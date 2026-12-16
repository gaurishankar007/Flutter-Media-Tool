# Download

> Status: built (v1 steps 1–2), not yet tested on every device. Feature folder: `lib/ui/features/download/`.

Paste a link → its preview opens by itself → choose Video / Audio / Photos and quality → download into the app's folder → the finished card offers Share and Remove. A YouTube playlist or channel link opens a list instead: pick videos by group and download each as its own job (see [Playlists and Channels](#playlists-and-channels)).

## Screens and Widgets

```text
download/
  providers/
    link_input/       link_input_notifier.dart       # field text, cleaned URL, detected site
    media_preview/    media_preview_notifier.dart    # resolve link + choices (keep-alive)
    download_queue/   download_queue_notifier.dart   # all jobs, progress, cancel/retry/share/remove (keep-alive)
    engine_status/    engine_status_notifier.dart    # engine init + yt-dlp update (keep-alive)
    recent_previews/  recent_previews_notifier.dart  # links previewed before (keep-alive)
  views/
    download/
      download_screen.dart
      widgets/ supported_sites_row.dart, link_status_panel.dart, download_jobs_section.dart, download_job_card.dart
        preview/                    # the inline preview card, not a sheet or route
          media_preview_section.dart, media_preview_body.dart, preview_header.dart, preview_media.dart,
          preview_loading.dart, video_quality_chips.dart, audio_quality_chips.dart, photo_selection_grid.dart,
          reencode_hint.dart, iphone_option.dart
          list/                     # playlist / channel preview
            list_preview_body.dart, list_header.dart, list_selection.dart, list_group_tile.dart,
            list_entry_row.dart, list_checkbox.dart, list_quality_chips.dart
        recent/                     # Recent previews
          recent_previews_section.dart, recent_preview_row.dart
```

The screen is a `ScreenScrollView`: header, `SupportedSitesRow`, `LinkField`, `LinkStatusPanel` (what the link is, hidden while its preview is open), `MediaPreviewSection` (the preview card, when open), `RecentPreviewsSection` (when no preview is open), then the job sections, or an empty state when there are no jobs.

## Providers

| Provider | Owns | Key methods |
| --- | --- | --- |
| `linkInputProvider` (`LinkInputNotifier`) | The field's text, the normalised URL, the detected `Site`, `LinkStatus` (empty / notALink / unsupported / recognised); starts the preview | `pasteFromClipboard()`, `onChanged()`, `openPreview()`, `clear()` |
| `mediaPreviewProvider` (`MediaPreviewNotifier`, keep-alive) | Preview status (`idle` when closed, `waitingForEngine`, …), the previewed `url`, `MediaInfo`, chosen kind, video option, audio quality, iPhone toggle, selected images, slideshow switch; for a playlist / channel the groups, chosen videos and quality cap | `start(url, site)`, `close()`, `retry()`, `selectKind()`, `selectOption()`, `selectAudioQuality()`, `setIphoneCompatible()`, `toggleImage()`, `toggleSelectAll()`, `setSlideshowVideo()`, `toggleEntry()`, `toggleCategory()`, `toggleAllEntries()`, `selectListQuality()`, `buildRequests()` |
| `downloadQueueProvider` (`DownloadQueueNotifier`, keep-alive) | All jobs (loaded from the database) + live progress per job; a "Downloaded and added to your Library" message when a job finishes | `enqueue(requests)`, `cancel(id)`, `retry(id)`, `dismiss(id)`, `clearFinished()`, `share(id)`, `remove(id)` |
| `recentPreviewsProvider` (`RecentPreviewsNotifier`, keep-alive) | Links whose preview loaded, newest first (from `RecentPreviewRepository.watch()`), and Show all | `toggleShowAll()`, `remove(url)`, `clear()` |
| `engineStatusProvider` (`EngineStatusNotifier`, keep-alive) | Engine init status, `EngineInfo`, update check / update status | `retry()`, `checkForUpdate()`, `update()` (see [Settings](settings.md#engine)) |

- The Download screen watches `engineStatusProvider` so the engine starts after the first frame and is ready when a link is pasted (see [App Startup](../architecture/app_startup.md#engine-init-runs-after-the-first-frame)).
- `MediaPreviewNotifier` resolves the link through `ResolveLinkUseCase` (engine probe or a photo extractor, see [Photo Extractors](../extractors/photo_extractors.md)). While the engine is initialising it shows "waiting for engine"; if the engine failed, photo posts and Threads still resolve without it (`worksWithoutEngine`), anything else shows the engine error with **Retry**.
- The preview is keep-alive, so it stays open across tabs until **Download** or the close button. `start` and `close` bump a generation counter, so a slow resolve of an older link can't overwrite a newer preview.

## Flow

```mermaid
sequenceDiagram
    participant V as DownloadScreen
    participant L as LinkInputNotifier
    participant P as MediaPreviewNotifier
    participant Q as DownloadQueueNotifier
    participant U as DownloadMediaUseCase
    V->>L: Paste / type
    L-->>V: normalised link + Site (recognised)
    L->>P: start(url, site), the card opens below the link
    P-->>V: MediaInfo (title, thumb, video options or post media)
    V->>P: choose kind / quality / images
    V->>Q: enqueue(P.buildRequests())
    V->>V: preview closes, link field clears
    Q->>U: run(job)
    U-->>Q: JobProgress stream (downloading, processing, saving)
    Q-->>V: DownloadJobCard updates
    U-->>Q: done (Library item ids)
    Q-->>V: card shows Share and Remove, toast "Downloaded and added to your Library"
```

## Preview

`MediaPreviewSection` shows a **Preview** section header with a close button (clears the link field too) and an `AppCard` holding `MediaPreviewBody` (loading, the error with **Retry**, or the choices below and the **Download** button). It opens and closes with `AnimatedSize`, and sits above the job sections.

**It starts by itself** (`LinkInputNotifier`), there is no Preview button:

- **Pasted** (the Paste button, or several characters at once): right away. The field then shows the bare link without tracking parameters.
- **Typed:** 1 s after typing stops, or on Enter. Typed text is never rewritten.
- **Cleared:** emptying the field closes the link's preview. One opened from Recent stays.

- `PreviewHeader`: thumbnail, title, uploader, site badge, duration.
- **Video preview:** `PreviewMedia` shows ▶ when the probe found a direct stream (`MediaInfo.previewStream`) and plays it inline with `video_player` (with the stream's HTTP headers). Without one, only the thumbnail shows (always on Linux, which has no video player).
- **Kind picker** (`SegmentedPicker`, only when there's more than one): Video, Audio (when the media has both), Photos (post media). The initial kind is Video, else Photos, else Audio.
- **Video:** `VideoQualityChips` with the options that exist and their size estimates; the default is the highest option at or below Settings' default quality, else Best. Then `IphoneOption` (default from Settings): on iOS and macOS the full **iPhone-compatible** switch, elsewhere a compact **Plays on iPhone** chip for videos meant for an iPhone. `ReencodeHint` shows when the chosen option needs a re-encode. The chip sizes and the Download button follow the switch, because H.264 and the original codecs differ in size (see [Media Engine](../engine/media_engine.md#probe)).
- **Audio:** `AudioQualityChips` (320 / 192 / 128 kbps, default from Settings).
- **Photos:** `PhotoSelectionGrid` with every item selected, tap to toggle, Select all / none. A TikTok slideshow (with music) adds a **Save as video** switch.
- The **Download** button reads "Download · 310 MB" (size when known), or "Download 6 photos" ("Download 6 items" when the post mixes photos and videos) for a post; it's disabled with nothing selected.

## Playlists and Channels

YouTube playlist (`/playlist?list=`) and channel links (`/@name`, `/channel/…`, `/c/…`, `/user/…`, and their tabs) are detected by `UrlUtils.looksLikeList`. `watch?v=…&list=…` stays a single video. `ResolveLinkUseCase` sends them to `MediaRepository.probeList`, a flat listing (`yt-dlp -J --flat-playlist`, see [Media Engine](../engine/media_engine.md#playlists-and-channels)) that returns a `MediaInfo` with `entries` (`ListEntry`: id, URL, title, length, thumbnail, `ListCategory`). Big channels take a while (thousands of videos can take minutes), so the loading text says so. An empty list fails with `DownloadMessages.emptyList`.

`ListPreviewBody` replaces the normal preview:

- `ListHeader`: avatar / cover, title, uploader · site · video count.
- `ListSelection`: "N of M selected · total length · about 4.2 GB" with Select all / none, then the groups as `ListGroupTile`s (tristate checkbox, expands to the videos, 30 at a time with **Show more**). Regular videos are grouped by length (`ListCategory`: under 1 min, up to 5 / 30 min, up to 1 / 3 / 4 h, over 4 h, unknown length); a channel's **Shorts** and past **Live streams** get their own groups (from the channel tab, or a `/shorts/` URL). Upcoming and live-now streams are left out. Nothing is selected at first.
- The size is an estimate: total length × a typical bitrate for the quality cap (`VideoQuality.typicalKbps`; Best counts as 1080p) or the MP3 bitrate, so expect about ±30 %. Videos without a length in the listing (most Shorts) aren't counted, and the size then ends in "+".
- **Video / Audio**, then for video `ListQualityChips` (a height cap: Best / 4K / 1440p / 1080p / 720p / 480p, default 1080p) and `IphoneOption`, with a hint that above 1080p some videos may be re-encoded; for audio the MP3 bitrate.
- **Download N videos** (`buildRequests()`) makes one `DownloadRequest` per chosen video, and `enqueue(requests)` adds them in list order with the toast "Added N downloads". Shorts are vertical, so their cap applies to the width (`cap × 16/9` height).
- Formats aren't known per video, so list jobs set `checkCodec`: after downloading, `MediaRepository.needsIphoneReencode` reads the video codec with ffmpeg and re-encodes only when it isn't H.264 or HEVC.

## Recent Previews

Every link whose preview loads is kept, so it can be opened again, for example to download it again after a failure or after the job card was dismissed.

- **Recorded** by `MediaPreviewNotifier` when a preview loads (`RecentPreviewRepository.record`): the previewed URL, site, title, uploader, thumbnail URL, the kind it opened on, whether it's a playlist / channel, and its video or item count. Stream URLs aren't kept (they expire). Opening the same link again moves it to the top. The newest **100** are kept (`recent_preview` table, see [Local Database](../core/local_database.md)); nothing leaves the device.
- **Shown** by `RecentPreviewsSection` under the preview, only while no preview is open: the 5 newest in an `AppCard`, then **Show all (N)** / **Show less**, and **Clear** in the section header. Hidden when empty.
- **Each row** (`RecentPreviewRow`): thumbnail (the kind's icon when the remote image has expired, as Instagram, TikTok and Facebook ones do), title, site badge and "YouTube · 120 videos · 3 h ago". Tapping it runs `start(url, site)`, which looks the link up again. ✕ removes it. Removing or clearing never touches downloaded files.

## Job Card

`DownloadJobCard` wraps the base `JobCard`:

| Stage | Shows | Actions |
| --- | --- | --- |
| `queued` | "Waiting…" | Cancel |
| `downloading` | Gradient bar, percent, speed, quality, ETA | Cancel |
| `processing` | Bar + step: Merging / Extracting audio / Converting for iPhone / Converting photos / Making slideshow / Finishing | Cancel |
| `saving` | Indeterminate bar | — |
| `done` | Quality (e.g. "1080p MP4", "MP3 320 kbps", "6 photos"), size | **Share**, **Remove**; tap → `MediaViewerRoute` on the job's Library items |
| `failed` | The failure's catalog text | **Dismiss**, the failure's own fix, **Retry** |
| `cancelled` | Quality | **Dismiss**, **Retry** |

The failure's own fix, chosen from its message:

| Failure | Extra action |
| --- | --- |
| `EngineMessages.extractorBroken` (site changed) | **Update engine** → `EngineStatusNotifier.update()` |
| `EngineMessages.needsLogin`, `EngineMessages.botCheck` | **Import cookies** → `CookiesRoute` |

When a job finishes, the screen shows the toast "Downloaded and added to your Library" (`DownloadMessages.addedToLibrary`).

Sections (`DownloadJobsSection`): **In progress** (queued, downloading, processing, saving) and **Finished** (done, failed, cancelled) with **Clear finished**. Dismiss and Clear finished remove cards only, never files.

### Share and Remove

- **Share** opens the system share sheet with the job's Library file(s) (all items of a post together). It never deletes anything and isn't followed by a "remove?" prompt, because the share sheet can't reliably tell the app whether the file was saved.
- **Remove** asks first (`ConfirmDialog`, destructive). On confirm, `LibraryRepository.remove` deletes the files, thumbnails and Library rows, then the card goes.

### Following the Library

`DownloadQueueNotifier` also watches `LibraryRepository.watchItems()`, so finished cards never point at deleted files. Deleting a download's items in the Library removes its `done` card (and its job row); deleting only some items of a photo post trims the card to the items left. After the first emission it only reacts to real removals (ids in the previous emission but not the current one), so a stale emission can't drop a job that has just finished saving. When the jobs load, cards whose items were deleted while the app was closed are dropped too.

The Library's **Save to Photos / Save to Files** with the "remove from app?" prompt is described in [Library](library.md#save-and-the-remove-prompt).

## Queue and Concurrency

- `DownloadQueueNotifier` runs at most **2** jobs at once; the rest wait as `queued` (oldest first).
- ffmpeg work (iPhone re-encode, slideshow, conversions) goes through the shared `FfmpegSlot`, so only one ffmpeg job runs at a time across downloads and the converter (see [Media Engine](../engine/media_engine.md#concurrency)).
- Jobs are saved to the `download_job` table on every stage change (not every percent), so the list survives a restart. Jobs that were queued or running when the app was killed come back as failed ("interrupted") with Retry.
- Closing the app stops everything it started (lookups, downloads, conversions) on every platform; see [Media Engine](../engine/media_engine.md#when-the-app-closes).

## Running in the Background

Every job kind reports to `BackgroundWorkRepository.report(ActivityJob)` (`ActivityKind.download | convert | tool`) on each progress change: `DownloadQueueNotifier` for each download, `ConvertJobNotifier` and `ToolJobNotifier` for theirs. The repository keeps the set of active jobs and:

- **Keeps the screen on** (`ScreenAwakeService`, `wakelock_plus`) while any job is active, on every platform. On iOS this is what keeps a long job alive: a locked phone suspends the app.
- **Android:** runs `DownloadService`, a foreground service whose notification shows the oldest running job (else the oldest queued one): its status ("Downloading", "Converting", "Saving"…), percent (indeterminate when unknown), "+N more" and a **Cancel** action. The type is `dataSync` while a download is active, else `mediaProcessing` on Android 15+. Cancel comes back through Pigeon (`BackgroundWorkFlutterApi.cancelRequested`); each notifier cancels the job if the id is its own. The service stops when nothing is active.
- **Result notifications:** when a job finishes or fails while the app isn't in front, `JobNotificationService` (`flutter_local_notifications`) posts one notification ("Download finished" + title, or the failure reason) on every platform. Cancelled jobs post nothing. The permission is asked when a job starts; jobs run even if it's denied.

Pigeon input: `lib/config/pigeon/background_work_api.dart` (Kotlin in `android/.../background/`). iOS and the desktops use `NoopBackgroundWorkService`. See [Android Engine](../engine/android_engine.md#running-in-the-background).

## DownloadMediaUseCase

`DownloadMediaUseCase.run(job)` streams `JobProgress`; the last one is done, failed or cancelled. `work/<jobId>/` is always cleared at the end.

1. **Video / audio** (`MediaRepository.download`, yt-dlp): downloading → processing steps → finished file + thumbnail.
2. If it's a video with iPhone-compatible on and the chosen option needs it (or, for playlist / channel jobs with `checkCodec`, the downloaded codec isn't H.264 / HEVC), `MediaRepository.convertForIphone` re-encodes (`convertingForIphone`).
3. **Posts** (photos / carousel videos / Threads, `PostRepository.download`, direct HTTP): downloads every chosen item, then, with "Convert photos to JPG" on, converts them (`convertingPhotos`). A TikTok slideshow with **Save as video** becomes one MP4 with the music instead (`makingSlideshow`).
4. `saving`: `LibraryRepository.addDownload` / `addPost` moves the files into `downloads/` and inserts the Library rows (a post's items share a `groupId`).
5. `done` with the Library item ids and total size; on any failure `failed` with the catalog message.
