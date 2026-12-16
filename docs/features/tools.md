# Tools

> Status: built. Run on macOS; not yet tested on Android, iOS, Windows and Linux. Feature folder: `lib/ui/features/tools/`.

The Tools tab (tab 3) is one grid of five cards. Two are editors (video, PDF), two are smaller tools (GIF maker, image editor) and the first opens [Convert & Compress](convert.md). Everything runs on the device and every result goes into the [Library](library.md).

## Table of Contents

- [Hub](#hub)
- [Tools](#tools)
- [Editors](#editors)
- [Video Editor](#video-editor)
- [PDF Editor](#pdf-editor)
- [Tool Screen](#tool-screen)
- [Providers](#providers)
- [Data Layer](#data-layer)
- [PDF Tools](#pdf-tools)
- [GIF, Video and Image Tools](#gif-video-and-image-tools)
- [Saving Results](#saving-results)
- [Limits](#limits)
- [Not Built](#not-built)

## Hub

`ToolsScreen` (`ToolsRoute`, tab `tools`) shows `ToolsGrid`: one `ToolGridTile` (icon, title, a few words) per `ToolCard`. Two columns on phones, three once each tile is at least 200 px wide.

| Card (`ToolCard`) | Opens |
| --- | --- |
| Convert & compress | `ConvertRoute` (`/tools/convert`) |
| Video editor | `VideoEditorRoute` (`/tools/video-editor`) |
| GIF maker | `GifMakerRoute` (`/tools/gif`) |
| PDF editor | `PdfEditorRoute` (`/tools/pdf-editor`) |
| Image editor | `ToolRoute(tool: .editImage)` (`/tools/tool`) |

```text
tools/
  hooks/
    use_editor_playback.dart, editor_playback.dart, playback_track.dart   # plays the video editor's timeline
    use_preview_player.dart    # one video_player (Video to GIF); failed on Linux
    use_ui_image.dart          # decodes a timeline picture for painting
  models/
    tool.dart                  # enum Tool: icon, title, body, input, startLabel, multiple, minSources
    tool_card.dart             # enum ToolCard: the hub's cards and their routes
    crop_aspect.dart           # original, 1:1, 4:5, 3:2, 16:9, 9:16
  providers/
    video_editor/              # timeline, selection, undo
    pdf_editor/                # pages, selection, save options, undo
    tool_sources/              # picked files        (GIF maker, image editor)
    tool_options/              # options + request   (GIF maker, image editor)
    tool_job/                  # running job + result (every tool and editor)
  widgets/                     # shared by both editors
    editor_scaffold.dart, editor_top_bar.dart, editor_tool_button.dart
  views/
    tools/                     # the hub
    video_editor/              # preview, transport, toolbar, timeline, frame and save sheets
    pdf_editor/                # page grid, toolbar, locked PDFs, save sheet and its sections
    gif_maker/                 # gif_maker_screen.dart
    tool/                      # ToolView (pick -> options -> run -> result) and its widgets
```

## Tools

`Tool` (enum) describes each job. `input` (`ToolInput`, in `lib/domain/models/`) decides the picker filters and which Library items are offered.

| Tool | Input | Files | Output |
| --- | --- | --- | --- |
| `editVideo` | video (+ audio for added sound) | 1+ | One MP4, or one video per clip (grouped) |
| `editPdf` | PDFs and images, mixed | 1+ | One PDF, several PDFs, or an image per page (grouped) |
| `videoToGif` | video | 1 | One GIF |
| `imagesToGif` | images | 2+ in order | One GIF |
| `gifToVideo` | GIF | 1 | One MP4 |
| `editImage` | image | 1 | One image |

| Input (`ToolInput.extensions`) | Extensions | From Photos |
| --- | --- | --- |
| `images` | jpg, jpeg, png, webp, heic, heif, bmp | Yes |
| `pages` | pdf and the image formats | Images only |
| `video` | mp4, mov, m4v, mkv, webm, avi, 3gp | Yes |
| `gif` | gif | No (Photos usually turns GIFs into stills) |
| `audio` | mp3, m4a, aac, opus, ogg, wav, flac | No |

## Editors

The video and PDF editors are full-screen pages built on `EditorScaffold`:

- **Before anything is picked** they show the usual pick tiles (From Library / Photos / Files). The job panel and result are the same as in the [tool screen](#tool-screen).
- **`EditorTopBar`** has ✕ **Exit**, Undo, Redo and **Save**. Exit asks first ("Exit without saving?"), then drops the edit and the working copies. Going back instead keeps the edit: the providers are keep-alive.
- **System use:** the top bar shows the device's CPU, GPU and RAM load (`SystemUsageStrip`), between the buttons on wide windows and in a row below them on phones. The tool, job and Convert screens show it under their title. See [System](system.md#usage-in-the-tools).
- **Undo / redo** cover every change to the timeline or the pages. Undo stops at the first picked files: it never empties the editor or leaves it.
- **Save** opens a sheet with the output options; its button starts the job.
- Items deleted in the Library leave the edit and its history, so a save never reads a missing file.

## Video Editor

`VideoEditorScreen` edits a `VideoEdit` (`lib/domain/models/video_edit.dart`): a video lane and two audio lanes of `TimelineClip`s, and the `TextOverlay`s on top.

- **Video lane:** clips always follow each other without gaps, overlapping only in a transition. Trim with the handles, split at the playhead, reorder, delete, add more videos.
- **Sound:** each clip has its own volume and Mute; a lane's speaker button turns the whole lane off. **Audio 1** and **Audio 2** take sound files that can be moved, trimmed and split; sounds in one lane never overlap (`placed` finds the nearest free spot). Sound that goes on after the video is cut off.
- **Frame** (`VideoShape`): Original, 16:9, 21:9, 9:16, 4:5, 1:1, with **Fill** (cut off what sticks out) or **Fit** (black bars). Each clip can be zoomed 1–4× and moved: pinch or drag on the preview, or use the Zoom slider.
- **Rotate and flip:** Rotate left / right, **Mirror** (left to right) and **Flip** (top to bottom) for the selected clip. A clip stores one form of each result: `quarterTurns`, then `mirrored`. The part in view stays in view, and the filmstrip turns too. With the Original shape, the frame follows the first clip as it shows; clips that don't match get black bars (`mixesShapes`).
- **Filters** (`VideoFilter`, `lib/domain/models/video_filter.dart`): **Filter** in the toolbar opens `EditorFilterSheet` for the selected clip (else the one under the playhead): 21 looks shown on the clip's still, a strength (10–100 %) and **Use on all clips**. On phones the looks are one row to swipe, and the page behind isn't dimmed, so the video stays in view.
  - Looks: Vivid, Bright, Warm, Cool, Golden hour, Yellow, Green, Teal, Blue, Purple, Pink, Red, Cinema, Moody, Neon, Faded, Vintage, Sepia, Black & white, Noir, Negative.
  - A look is one colour matrix (`VideoFilter.matrix`), used by the preview and filmstrip (`FilteredPicture`) and by the export, so they match. Black bars and texts aren't filtered.
- **Transitions** (`VideoTransition`): the round button where two clips meet, or **Transition** in the toolbar, opens `EditorTransitionSheet`: the style, its length (0.3–2 s) and **Use between all clips** (3 clips or more). A choice plays at once (`EditorPlayback.playRange`).
  - Styles: Crossfade, Fade through black, Slide, Slide back, Wipe, Soft wipe, Swipe up / down, Whip pan, Whip up, Zoom in, Flash, Glitch, Blur, Circle, Clock, Doors, Shutter, Iris, Box, Squeeze, Blinds, Black and white.
  - The transition belongs to the clip that comes in, and is ignored while that clip is first. The second half of a split starts without one.
  - Both clips show at once, so the video gets shorter by the overlap, at most half of either clip (`VideoEdit.overlapOf`). Added sound stays where it is. The clips' own sound crossfades.
- **Text** (`TextOverlay`, `lib/domain/models/text_overlay.dart`): **Add text** opens `editor_text_sheet.dart` with four starting points: Title, Subtitle, Caption and Watermark (shown for the whole video).
  - **Style** (`TextLook`): Outline, Shadow, Dark box, Colour label, Neon, See-through. Also 10 colours, 4 fonts, size, and a position (seven presets, or drag it on the preview; pinch to resize).
  - **Animation** (`TextMotion`): None, Fade, Slide up, Pop, Typing, Word by word. A looping sample in the sheet shows it.
  - Each text has its own tile in the **Text** lane: drag it to move it, drag its ends to change how long it shows. Texts that overlap in time get their own row (`VideoEdit.textRows`).
  - `TextOverlayArt` (`lib/core/utils/`) draws the text for both the preview and the export, so they match, including emoji and non-Latin scripts. A text left blank is removed.
- **Timeline:** filmstrips and waveforms (`TimelineArt`, made by ffmpeg in the background), a ruler, a playhead, and zoom.
- **Playback** (`EditorPlayback`) plays the edit without rendering it: one player per video (at most 3 open, phones have few hardware decoders) and one per added sound, sought and silenced as the playhead passes. The preview and the export both place pictures with `VideoEdit.pictureOf`, so they match. In a transition the leaving clip leads the clock and the one coming in follows on its own player (a file on both sides gets a second one); `TransitionPicture` draws the look with the maths of the export's filters (glitch and blurs are close, not exact; Clock has a hard edge). Linux has no player: a note says the clip can't be played, but editing and saving work.
- **Layout** (`EditorWorkspace`): wide windows have a side panel for settings and tools. Phones and small tablets stack the preview over the timeline (`EditorStack`), with the tools always pinned at the bottom; only the timeline and settings scroll on short screens. A phone on its side shows the preview next to the timeline.
- **Shortcuts** (desktop): Space plays / pauses, S splits, Delete / Backspace removes, ← → step 0.1 s (1 s with Shift), ⌘Z / Ctrl+Z undoes, with Shift redoes.

The save sheet offers **One video** or **Separate videos** (several clips, no added sound, transitions or text). **Frame-exact cut** appears when the streams could be copied; otherwise a note says the video is re-encoded.

## PDF Editor

`PdfEditorScreen` edits a list of `PdfEditPage`s (`lib/domain/models/pdf_edit.dart`): a page of any added PDF, or an image that becomes a page. It merges, splits, reorders, rotates, deletes, compresses and unlocks in one place.

- **Pages:** tap to select, press and hold to drag (the whole selection moves with it). The toolbar selects all, rotates, moves and deletes the selected pages.
- **Locked PDFs** show a `LockedPdfCard` with a password field. `unlockPdf` makes an unlocked working copy whose pages join the others; the saved file has no password.
- **Shortcuts** (desktop): ← → move the selection, Delete / Backspace removes it, ⌘A / Ctrl+A selects all, ⌘Z / Ctrl+Z undoes, with Shift redoes.

The save sheet (`PdfExport`):

| Save as | Options |
| --- | --- |
| **One PDF** | Compression |
| **Several PDFs** | Every page / every few pages / ranges (`1-3, 5, 8-10`), with the number of PDFs it makes; Compression |
| **Images** | JPG / PNG; Screen 96 / Standard 150 / Print 300 dpi |

- **Compression:** None, Light (150 dpi, q80), Medium (120 dpi, q65), Strong (96 dpi, q50).
- **Pages made from images** (shown when there are any): A4 / Letter / Fit image; orientation Auto / Portrait / Landscape; margin None / Small / Large.

## Tool Screen

`ToolView(tool:, title:, modes:)` is the pick → options → run → result page. `ToolScreen` shows it for the image editor. `GifMakerScreen` puts a `SegmentedPicker` (From video / From images / GIF to MP4) on top of it; each mode keeps its own files, options and job, and the screen reopens at the mode that has a job or picks.

1. **Pick.** `ToolSourceTiles`: **From Library** (`LibraryPickerSheet`, limited to the input's formats), **From Photos** (images and videos) and **From Files**. Picked files are copied into `work/source-<uuid>/`; Library files are read in place. Files of the wrong type are skipped; the pick fails only when none could be read.
2. **Arrange and choose.** `ToolSourceList` shows the picks (Images to GIF can reorder, remove and add). `ToolOptions` shows the tool's options and `OptionNote` any problem to fix.
3. **Run.** The pinned `ToolStartButton` is enabled only when the options make a request. `ToolJobPanel` shows a `JobCard` with "Waiting for another conversion to finish…" while the ffmpeg slot is taken, percent, ETA and **Cancel**, then **Try again** after a failure or cancel. The screen stays on, Android shows the job in the ongoing notification, and a notification follows when it ends in the background (see [Download](download.md#running-in-the-background)).
4. **Result.** `ToolResultSection` shows thumbnails, the file count and the size before → after. `ToolResultActions`: **Open** (the viewer, or the [post page](library.md#post-page) for several), **Share**, **Done** (forgets the job and the picks).

### Options

| Tool | Options |
| --- | --- |
| Video to GIF | The part (first 5 s by default), 10 / 12 / 15 / 20 / 24 fps, width 320 / 480 / 640 / 800 px |
| Images to GIF | Seconds per image (0.25 / 0.5 / 1 / 2 / 3), width. Every frame takes the first image's shape (white bars around others). |
| GIF to MP4 | — |
| Image editor | Rotate left / right, flip, crop (Original, 1:1, 4:5, 3:2, 16:9, 9:16, centred), size 25–400 % (default 100 %, long side capped at 8000 px), JPG / PNG (starts as PNG for PNG files, else JPG). A live preview (`EditPreview`) and the output's pixel size. Options reset with each new image. |

**Video to GIF's part** is picked on the video: `VideoPreview` with tenth-of-a-second times, `ClipTimeline` (the part on a bar of the whole video) and `ClipEditor` (a `RangeSlider`, **Start here** / **End here**). On Linux there's no player, so only the slider works.

## Providers

All are keep-alive, so picks, edits and jobs survive leaving the screen.

| Provider | Owns | Key methods |
| --- | --- | --- |
| `videoEditorProvider` (`VideoEditorNotifier`) | `VideoEdit`, selected clip or text, timeline art, undo / redo | `pickVideos()`, `pickAudio(lane, at)`, `split(at)`, `trim()`, `moveSound()`, `moveSelected()`, `removeSelected()`, `setVolume()`, `frameClip()`, `rotateSelected()`, `flipSelectedHorizontally()`, `flipSelectedVertically()`, `setTransition()`, `useTransitionEverywhere()`, `setFilter()`, `useFilterEverywhere()`, `addText()`, `changeText()`, `removeText()`, `setShape()`, `setFills()`, `toggleLane()`, `setSeparate()`, `setExact()`, `undo()`, `redo()`, `clear()` |
| `pdfEditorProvider` (`PdfEditorNotifier`) | Pages, selection, locked PDFs, page thumbnails, `PdfExport`, undo / redo | `pick()`, `unlock()`, `removeLocked()`, `toggle()`, `toggleAll()`, `rotateSelected()`, `moveSelected()`, `deleteSelected()`, `drop(id, target:)`, `changeExport()`, `undo()`, `redo()`, `clear()` |
| `toolSourcesProvider(tool)` (family) | The picked `LocalMediaInfo`s in order | `pick()`, `pickFromLibrary()`, `remove()`, `reorder()`, `clear()` |
| `toolOptionsProvider(tool)` (family) | The options, and the `ToolRequest` or `problem` they make | `change(edit)`, `setRange()`, `setRangeStart()`, `setRangeEnd()`, `rotateImage()` |
| `toolJobProvider(tool)` (family) | `jobId`, `request`, `JobProgress`, the result items | `start(request)`, `cancel()`, `reset()`, `share()` |

- A continuous change with the same tag (dragging a volume slider) undoes as one step.
- A new pick resets the options that depend on the file. Single-file tools replace their pick; the others append.
- Sources, editors and jobs watch `LibraryRepository.watchItems()` and react only to real removals.

## Data Layer

```mermaid
flowchart LR
    J["ToolJobNotifier"] --> U["RunToolUseCase"]
    U --> R["ToolRepositoryImpl"]
    R -- "EditPdfRequest" --> P["PdfToolRunner"]
    R -- "MediaToolRequest" --> M["MediaToolRunner"]
    P --> PS["PdfService (pdfrx + pdf)"]
    P & M --> I["ImageService / ImageConvertService"]
    M --> E["MediaEngine.ffmpeg (FfmpegSlot)"]
    R -- "save" --> L["LibraryLocalService (origin: tool)"]
```

- **`ToolRequest`** (`lib/domain/models/tool_request.dart`) is sealed: `EditPdfRequest`, and `MediaToolRequest` with `EditVideoRequest`, `VideoToGifRequest`, `ImagesToGifRequest`, `GifToVideoRequest`, `EditImageRequest`. Each holds its sources and options and knows its `outputKind`; `EditVideoRequest` also decides whether streams can be copied (`copies`, `copiesPicture`) and whether there's anything to save (`changesNothing`).
- **`RunToolUseCase`** turns `ToolEvent`s into `JobProgress`, saves the outputs to the Library and always clears `work/<jobId>/`.
- **`ToolRepository`**: `pick`, `fromLibrary`, `discard`, `pageThumbnails` (a stream of 360 px page images), `unlockPdf`, `timelineArt`, `run` (refuses PDFs that are still locked), `save`, `cancel`, `clearWork`.
- **`LocalMediaReader`** (`lib/data/repositories/helpers/`, shared with Convert) reads images with the image decoder, PDFs with PDFium, video and audio with `ffmpeg -i`. It also makes filmstrips and waveforms.
- **Runners** (`PdfToolRunner`, `MediaToolRunner`, with the `ToolRunnerSteps` mixin) check a per-job cancel flag between steps and run each step through `attempt(action, step, fallback:)`.
- **Errors:** `PdfErrorTranslator` turns pdfrx's `PdfPasswordException` into `ToolsMessages.wrongPassword` and any other `PdfException` into `pdfFailed` (see [Error Handling](../core/error_handling.md#translators)).

## PDF Tools

`PdfService` (`lib/data/services/platform/pdf_service.dart`) works the same on every platform: **pdfrx** (PDFium) opens, measures, renders, assembles and unlocks; **`pdf`** (pure Dart) lays JPEGs out on pages. Neither uses ffmpeg, so a PDF save never waits for the slot.

`PdfToolRunner` saves an edit in this order:

1. **Untouched?** All pages of one PDF in order, saved as one PDF without compression, are copied as they are (`untouchedPdf`), so links, forms and bookmarks survive.
2. **Compose:** images → full-size JPGs → PDF pages (`imagesToPdf`; quarter turns are written by `TurnedJpeg` without re-encoding), then `assemble` puts every page in one new PDF.
3. **Compress** (if asked): each page is rendered at the level's dpi → JPG → a page of the original size. If that isn't smaller, the uncompressed PDF is kept.
4. **Output:** the PDF, one `assemble` per part, or one image and thumbnail per page.

## GIF, Video and Image Tools

`MediaToolRunner` takes the shared `FfmpegSlot` first (see [Media Engine](../engine/media_engine.md#concurrency)). Arguments come from `FfmpegCommandBuilder` (commands in [ffmpeg Recipes](../engine/ffmpeg_recipes.md#tools)).

- **Video editor:**
  - **Stream copy** when each output is one clip with its sound as it is or gone, and not turned, flipped, filtered or reframed. Cuts land on keyframes unless **Frame-exact cut** is on. The container is kept, except AVI / 3GP → MKV and M4V → MP4.
  - **Picture copied, sound redone** when only the sound of one whole H.264 / HEVC video changes.
  - **Re-encode** otherwise: one `editVideo` command, tried encoder by encoder. Clips from different files take the first one's frame (or the chosen shape) at 30 fps; transitions also make it 30 fps.
  - **Text:** `TextOverlayRenderer` (`lib/data/services/platform/`) first draws each text as PNG pictures at the output's size (a still one is a single picture, an animated one a short sequence) into the job's work folder; the same command lays them over the video.
  - Neighbouring clips that only were split are joined again first (`joinedVideo`).
- **Video to GIF:** one pass with `palettegen` / `paletteuse`.
- **Images to GIF:** each image → JPG (platform decoder) → `fitFrame` on a white canvas → `gifFromFrames`.
- **GIF to MP4:** `gifToVideo`, tried encoder by encoder.
- **Image editor:** JPG and HEIC are first made upright (q100) by the platform decoder, then one `editImage` (crop → scale → sharpen → transpose → flip). The crop is a `CropRect` in fractions applied before the turn.
- **Stills:** videos get a frame at 10 %, GIFs their first frame, images `ImageService.thumbnail`.

## Saving Results

`ToolRepositoryImpl.save`:

- **Title:** "<first title> and more" when several files went in, otherwise the source's title.
- **Files and rows:** each output is moved into `downloads/` (unique name), its still into `thumbnails/<id>.jpg`, and a `LibraryItem` is added with `origin: 'tool'` and the source item's site, uploader and URL.
- **Several outputs** share a `groupId` and are titled "<title> 1", "<title> 2"…; the Library shows them as one card.
- **Failure:** if an insert fails, the rows and moved files are removed again.

## Limits

- **PDF compression** rasterises pages: text can't be selected or searched afterwards. It suits scans.
- **Edited PDFs** keep page content, but links, forms and bookmarks may be lost.
- **Image crop** has centred presets only (no drag handles).
- **GIF encoder** on Android / iOS depends on the bundled ffmpeg build; if `gif` or `palettegen` is missing, GIF tools fail with `ToolsMessages.failed`. Untested.
- **Windows builds** need Developer Mode on (pdfrx's build uses symlinks); see [Development](../architecture/development.md#running).

## Not Built

- **Video:** speed changes.
- **AI upscale and remove background:** they need ML models plus native inference on each platform. Plan them as their own project.
- **Protect PDF:** pdfrx and `pdf` can remove a password but not write encryption.
- **Word ↔ PDF, zip / unzip:** skipped.
- **Later ideas** (to discuss): OCR from images and the live camera, search by image, transcripts of YouTube links and imported videos.
