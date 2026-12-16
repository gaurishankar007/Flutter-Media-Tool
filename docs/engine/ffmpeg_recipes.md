# yt-dlp and ffmpeg Recipes

> The yt-dlp format/MP3 lines and the iPhone re-encode were tested on real downloads during planning (yt-dlp 2026.11.23). Compression presets are starting values: tune them on real files.

All of these are built in Dart by `YtDlpArgsBuilder` and `FfmpegCommandBuilder` (`lib/data/services/platform/media_engine/builders/`). The platform engines only run them. Every long-running ffmpeg command starts with `-hide_banner -nostats -progress pipe:1 -y -i <input>` so progress arrives on stdout as `out_time_us=` / `speed=` lines.

## Download

The common args (output template, thumbnail, progress, cookies) are in [Media Engine: Download Args](media_engine.md#download-args). `<cap>` below is `[height<=N]` for a chosen quality, empty for Best.

**iPhone-compatible on, tier has H.264:** prefer H.264 + AAC so the MP4 is only a remux:

```
-f "bv*<cap>[vcodec^=avc1]+ba[ext=m4a]/bv*<cap>[vcodec^=avc1]+ba/b<cap>[vcodec^=avc1]/bv*<cap>+ba/b<cap>/b" --merge-output-format mp4
```

**iPhone-compatible on, no H.264 at that height** (YouTube 1440p/4K is VP9/AV1 only): take the best streams, then run the [iPhone re-encode](#iphone-compatible-re-encode):

```
-f "bv*<cap>+ba/b<cap>/b" --merge-output-format mkv
```

**iPhone-compatible off:** original codecs:

```
-f "bv*<cap>+ba/b<cap>/b" --merge-output-format mp4/mkv
```

**MP3:**

```
-f "ba/b" -x --audio-format mp3 --audio-quality <320|192|128>K --embed-thumbnail --add-metadata
```

## iPhone-compatible Re-encode

`FfmpegCommandBuilder.iphoneVideo` (after a download whose tier had no H.264; also the converter's fallback for MP4/MOV):

```
ffmpeg ... -i in.mkv <video args> -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart out.mp4
```

| Encoder | Video args |
| --- | --- |
| `hevc_videotoolbox` | `-c:v hevc_videotoolbox -q:v 65 -tag:v hvc1` |
| `hevc_mediacodec` | `-c:v hevc_mediacodec -b:v 20M / 12M / 8M -tag:v hvc1` (≥2000 / ≥1400 / smaller short side) |
| `h264_videotoolbox` | `-c:v h264_videotoolbox -q:v 65` |
| `libx264` | `-c:v libx264 -preset veryfast -crf 23` |

- `-tag:v hvc1` is **required** for HEVC, or Apple Photos refuses the file.
- When the streams are already H.264/HEVC (+ AAC), the converter only remuxes (see [Convert](#convert)).

## Encoder Choice

`FfmpegCommandBuilder.iphoneEncoders(available)` orders the encoders from `EngineInfo.encoders` (read from `ffmpeg -hide_banner -encoders` at init):

1. `hevc_videotoolbox` (iOS / macOS, hardware)
2. `hevc_mediacodec` (Android, hardware)
3. `h264_videotoolbox` (iOS / macOS)
4. `libx264` (always last, the safe fallback)

Only the ones the engine reports are used (plus `libx264`). The repositories build one command per encoder and try them in order: hardware encoders fail on some devices, so each is a fallback for the one before. Hardware encoders take a bitrate (`-b:v`, mediacodec) or a quality (`-q:v`, videotoolbox); `libx264` takes `-crf`.

## Convert

`ConvertRepositoryImpl._commands`:

| From → To | Command |
| --- | --- |
| Video → MP4 / MOV (video already H.264/HEVC) | `remux`: `-map 0:v:0 -map 0:a:0? -c copy [-tag:v hvc1 for HEVC] [-c:a aac -b:a 192k if the audio isn't AAC and iPhone-compatible is on] -movflags +faststart`; the iPhone re-encode is added as a fallback if the remux fails |
| Video → MP4 / MOV (other codecs) | iPhone re-encode above (one command per encoder) |
| Video → MKV | `remux`: `-c copy` (MKV takes almost anything) |
| Video → WebM | `-c:v libvpx-vp9 -crf 32 -b:v 0 -row-mt 1 -c:a libopus -b:a 128k` (slow; offered only when `libvpx-vp9` is in the encoder list) |
| Video / audio → MP3 | `-vn -map 0:a:0 -c:a libmp3lame -q:a 0` |
| Video / audio → M4A | `-vn -map 0:a:0 -c:a copy -movflags +faststart` if the audio is AAC, else `-c:a aac -b:a 192k` |

`-map 0:v:0 -map 0:a:0?` keeps only the first video and audio stream: subtitles and cover art often can't go into the new container. Audio files can only become MP3 or M4A.

## Compress Video

Output is always MP4. Presets (`VideoCompressPreset`):

| Preset | libx264 CRF | videotoolbox `-q:v` | Bitrate (1080p / 720p / 480p), for mediacodec | Audio |
| --- | --- | --- | --- | --- |
| High | 23 | 65 | 6 / 3.5 / 1.8 Mbps | AAC 160k |
| Medium | 28 | 55 | 4 / 2.5 / 1.2 Mbps | AAC 128k |
| Small | 32 | 45 | 2.5 / 1.5 / 0.8 Mbps | AAC 96k |

Above 1080p the bitrate grows with the pixel count.

- Resolution: `-vf "scale=-2:<height>"` (portrait: `scale=<height>:-2`, so the short side is scaled), only ever downscaling.
- **"Aim for about N MB"** (single pass): `videoKbps = N × 8 × 1024 × 1024 / durationSeconds / 1000 − audioKbps`, then `-b:v <rate>k -maxrate <1.5×rate>k -bufsize <2×rate>k` with any encoder. Below 300 kbps (`ConvertRequest.minVideoKbps`) the UI warns that the target is too small.
- HEVC output gets `-tag:v hvc1`; all output `-pix_fmt yuv420p -movflags +faststart`.
- Exact-size two-pass encoding is **deferred** (later stage).

## Images

Photos are handled with `flutter_image_compress` (native encoders, fast) on Android, iOS and macOS. Windows and Linux have no plugin, so they use the bundled ffmpeg (below):

- **Download:** with **Convert photos to JPG** on (Settings), photo-post images that aren't JPG (WebP, HEIC, PNG, …) are re-encoded to **JPG quality 92** (`ImageService.toJpg`).
- **Convert** (`ImageConvertService`): to JPG, PNG, WebP or HEIC. HEIC output is hidden on Android (it depends on the device's hardware encoder; later), WebP output is hidden on macOS (the macOS plugin writes JPEG when asked for WebP).
- **Compress:** longest side 4096 / 2048 / 1080 px or a percentage, quality slider 40–100 (default 80), **strip metadata** on by default (removes GPS location; EXIF is only ever kept for JPG).

**Windows and Linux** (`FfmpegCommandBuilder.image`, run by `FfmpegImageService` / `FfmpegImageConvertService` outside the `FfmpegSlot`):

```
ffmpeg -hide_banner -nostats -y -i <in> \
       [-vf "scale='if(gt(iw,ih),-1,min(S,iw))':'if(gt(iw,ih),min(S,ih),-1)'"] \
       -c:v mjpeg -q:v <2..31>      # JPG: quality 100 → 2, 0 → 31
     | -c:v png
     | -c:v libwebp -quality <q>
       -frames:v 1 -update 1 <out>
```

The scale filter sets the short side to `S` and never upscales. Output is JPG, PNG or WebP (no HEIC); metadata is always dropped. The decoded size comes from `dart:ui` on every platform.

## Tools

Built by `FfmpegCommandBuilder` for the [Tools](../features/tools.md) tab and run by `MediaToolRunner` inside the `FfmpegSlot`. Not yet tested on real files.

### GIF

**Video → GIF** (`gifFromVideo`): one pass, with a palette made from the clip itself (far fewer bands than ffmpeg's default GIF colours):

```
ffmpeg -hide_banner -nostats -progress pipe:1 -y -ss <start> -t <length> -i in.mp4 \
       -vf "fps=<fps>,scale=<width>:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5" \
       -loop 0 out.gif
```

**Images → GIF.** First, each image (already an upright JPG) is fitted onto a white canvas shaped like the first image (`fitFrame`):

```
ffmpeg -hide_banner -nostats -y -i image-1.jpg \
       -vf "scale=W:H:force_original_aspect_ratio=decrease:flags=lanczos,pad=W:H:(ow-iw)/2:(oh-ih)/2:color=white,format=rgb24" \
       -frames:v 1 -update 1 frames/001.png
```

Then the frames become a GIF (`gifFromFrames`), each shown for `<s>` seconds:

```
ffmpeg ... -framerate 1/<s> -start_number 1 -i frames/%03d.png -vf "<the palette chain above>" -loop 0 out.gif
```

ffmpeg doesn't create `frames/`, so the runner does. The GIF tools need the `gif` encoder and the `palettegen` / `paletteuse` filters; the mobile ffmpeg builds haven't been checked for them yet.

**GIF → MP4** (`gifToVideo`), one command per encoder (the iPhone encoders, then `libx264`):

```
ffmpeg ... -i in.gif -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" <video args> -pix_fmt yuv420p -an -movflags +faststart out.mp4
```

Video args are a fixed-quality version of the [encoder table](#iphone-compatible-re-encode): videotoolbox `-q:v 65`, mediacodec `-b:v 8M`, `libx264 -preset veryfast -crf 23`. HEVC adds `-tag:v hvc1`.

### Video Editor

**One clip, streams copied** (`trim`), also once per clip for separate videos:

```
ffmpeg ... -ss <start> -i in.mp4 -t <length> -map 0:v:0 -map 0:a:0? (or -map 0:v:0 -an without sound) \
       -c copy -avoid_negative_ts make_zero -movflags +faststart out.<ext>
```

Cuts land on keyframes. A stream copy keeps the source container, except AVI / 3GP (→ MKV) and M4V (→ MP4).

**Everything else** (`editVideo`): every clip and every added sound is its own input, so `-ss` seeks fast and reordered clips don't pile up in memory.

```
ffmpeg ... -ss 2.000 -t 8.000 -i a.mp4 -ss 0.000 -t 5.000 -i b.mp4 -ss 0.000 -t 13.000 -i music.m4a -filter_complex \
  "[0:v:0]setpts=PTS-STARTPTS,<picture>[v0];\
   [0:a:0]asetpts=PTS-STARTPTS,<format>,volume=1.000,apad,atrim=duration=8.000[a0];\
   [1:v:0]setpts=PTS-STARTPTS,<picture>[v1];\
   anullsrc=r=48000:cl=stereo,atrim=duration=5.000[a1];\
   [v0][a0][v1][a1]concat=n=2:v=1:a=1[v][base];\
   [2:a:0]asetpts=PTS-STARTPTS,<format>,volume=0.500,adelay=0:all=1[m0];\
   [base][m0]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,alimiter=limit=0.95:level=0[a]" \
  -map "[v]" -map "[a]" <video args> -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart out.mp4
```

- `<picture>`: `scale=trunc(iw/2)*2:trunc(ih/2)*2` when the frame stays the source's. Otherwise `crop=…,scale=…,pad=<frame>:(ow-iw)/2:(oh-ih)/2,setsar=1[,fps=30],format=yuv420p`: crop to what shows (zoom, position, Fill), scale, then black bars (Fit). `fps=30` only when clips come from different files or there's a transition. A turned clip starts with `transpose=1` (per clockwise quarter; `transpose=2` for three), a mirrored one then adds `hflip`.
- **Transitions:** clips between two transitions are joined with `concat` first; each group is then blended into what came before. `offset` is where the incoming clip starts on the timeline:

  ```
  [v0][a0]concat=n=1:v=1:a=1[c0][g0];[c0]fps=30,settb=AVTB,tpad=stop_mode=clone:stop_duration=0.5[p0];\
  [v1][a1]concat=n=1:v=1:a=1[c1][g1];[c1]fps=30,settb=AVTB[p1];\
  [p0][p1]xfade=transition=slideleft:duration=0.500:offset=7.500[v];[g0][g1]acrossfade=d=0.500:c1=qsin:c2=qsin[base]
  ```

  `xfade` needs the same size, steady rate and time base on both sides; `tpad` covers a picture that ends a little before its clip. Whip pan and Whip up add `avgblur` along the movement, Glitch adds `chromashift`, both with `enable='between(t,…)'` so the rest of the video isn't touched. Only `xfade` looks that older ffmpeg versions have are used (none of the 6.1+ `wind` / 7.0+ `cover` and `reveal` ones).
- **Filters:** a filtered clip gets `format=yuv420p,scale=in_color_matrix=bt709:in_range=tv,format=rgba,colorchannelmixer=rr=…:rg=…:rb=…:ra=…:…,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p` after its scale and before the black bars. `ra` / `ga` / `ba` add a constant, because the alpha is always full. The same matrix in and out leaves unchanged colours as they were.
- **Text:** each text is a PNG input made by `TextOverlayRenderer` (one picture, or a numbered sequence when it's animated), shifted to its start and laid over the finished picture with `overlay`, enabled only while it shows. `settb=AVTB` must come before the `setpts` that shifts it: otherwise ffmpeg rounds the start to the picture sequence's own coarse time base and the text comes in early.
- `<format>`: `aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo`. Each clip's sound is padded or cut to its picture's length so later clips stay in sync; a silent clip gets `anullsrc`. With no sound at all the audio chains are left out (`a=0`).
- **Only the sound of one whole H.264 / HEVC video changes:** the picture is mapped with `-map 0:v:0 -c:v copy` (`-tag:v hvc1` for HEVC) and only the audio chain runs. A re-encode follows if that fails.
- Video args are the same fixed-quality ones as GIF → MP4 above, tried encoder by encoder.

**Timeline pictures** (`filmstrip`, `waveform`):

```
ffmpeg ... -skip_frame nokey -i in.mp4 -an -vf "fps=20/<seconds>:round=up,scale=-2:96,tpad=stop_mode=clone:stop=20,tile=20x1" -frames:v 1 -q:v 5 -update 1 strip.jpg
ffmpeg ... -i in.m4a -filter_complex "[0:a:0]aformat=channel_layouts=mono,showwavespic=s=2400x96:colors=white" -frames:v 1 -update 1 wave.png
```

### Image Editor

`editImage` runs on an upright input: JPG and HEIC are first re-encoded by the platform decoder (`ImageService.toJpg`, quality 100) so that EXIF rotation is applied. It's one ffmpeg command:

```
ffmpeg -hide_banner -nostats -y -i in.jpg \
       -vf "crop=w:h:x:y,scale=W:H:flags=lanczos,unsharp=5:5:0.6:5:5:0.0,transpose=1,hflip,vflip" \
       -c:v mjpeg -q:v <2..31> | -c:v png \
       -frames:v 1 -update 1 out.jpg
```

Only the filters that apply are added:
- **Resize:** `scale` to the exact size; `unsharp` only when enlarging.
- **Rotate & crop:** `crop` in pixels, applied before the turn; `transpose=1` for each clockwise quarter turn (`transpose=2` for one turn counter-clockwise); then the flips.

JPG quality maps 100 → `-q:v 2` and 0 → `-q:v 31` (resize uses 92).

## TikTok Slideshow → Video (optional)

`FfmpegCommandBuilder.slideshow`, used for TikTok photo posts with **Save as video**:

```
ffmpeg ... -framerate 1/3 -start_number 1 -i <work>/%02d.jpg -i music.m4a \
       -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
       -r 30 <video args> -c:a aac -b:a 192k -shortest -movflags +faststart out.mp4
```

Each image is shown 3 s. Video args follow the [encoder table](#iphone-compatible-re-encode) (mediacodec at 6M, `libx264` adds `-tune stillimage`).

## Thumbnail Frame

```
ffmpeg -hide_banner -nostats -y -ss <10% of duration> -i in.mp4 -frames:v 1 -vf "scale=480:-2" -q:v 4 thumb.jpg
```

Used for converted videos and imported source videos. Downloads use yt-dlp's own thumbnail (`--write-thumbnail --convert-thumbnails jpg`).

## Reading a Local File

```
ffmpeg -hide_banner -i <file>
```

No output file, so ffmpeg prints the input summary to stderr and exits with an error; `FfmpegInfoParser` reads it. See [Media Engine: Reading Local Files](media_engine.md#reading-local-files).
