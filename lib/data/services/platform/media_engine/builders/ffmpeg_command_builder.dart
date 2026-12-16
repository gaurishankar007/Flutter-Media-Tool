import 'dart:math' as math;

import 'package:media_tool/domain/models/video_transition.dart';

/// Builds every ffmpeg command line. See docs/engine/ffmpeg_recipes.md.
abstract final class FfmpegCommandBuilder {
  /// Video encoders to try for an iPhone-compatible MP4, best first, from
  /// what the engine reported. libx264 is always last as the safe fallback.
  static List<String> iphoneEncoders(List<String> available) => [
    for (final encoder in ['hevc_videotoolbox', 'hevc_mediacodec', 'h264_videotoolbox'])
      if (available.contains(encoder)) encoder,
    'libx264',
  ];

  /// Re-encode to an MP4 the iPhone Photos app plays: HEVC (`hvc1` tag) or
  /// H.264, AAC audio, faststart. Progress goes to stdout (`out_time_us=`).
  static List<String> iphoneVideo({
    required String input,
    required String output,
    required String encoder,
    int? height,
  }) => [
    '-hide_banner',
    '-nostats',
    '-progress',
    'pipe:1',
    '-y',
    '-i',
    input,
    ...switch (encoder) {
      'hevc_videotoolbox' => ['-c:v', encoder, '-q:v', '65', '-tag:v', 'hvc1'],
      'hevc_mediacodec' => ['-c:v', encoder, '-b:v', _hevcBitrate(height), '-tag:v', 'hvc1'],
      'h264_videotoolbox' => ['-c:v', encoder, '-q:v', '65'],
      _ => ['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '23'],
    },
    '-pix_fmt',
    'yuv420p',
    '-c:a',
    'aac',
    '-b:a',
    '192k',
    '-movflags',
    '+faststart',
    output,
  ];

  /// TikTok slideshow → MP4: [imagePattern] (`/work/%02d.jpg`, numbered from
  /// 01) shown [secondsPerImage] each over the music, 1080×1920 with padding.
  /// See docs/engine/ffmpeg_recipes.md#tiktok-slideshow--video-optional.
  static List<String> slideshow({
    required String imagePattern,
    required String music,
    required String output,
    required String encoder,
    int secondsPerImage = 3,
  }) => [
    '-hide_banner',
    '-nostats',
    '-progress',
    'pipe:1',
    '-y',
    '-framerate',
    '1/$secondsPerImage',
    '-start_number',
    '1',
    '-i',
    imagePattern,
    '-i',
    music,
    '-vf',
    'scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,format=yuv420p',
    '-r',
    '30',
    ...switch (encoder) {
      'hevc_videotoolbox' => ['-c:v', encoder, '-q:v', '65', '-tag:v', 'hvc1'],
      'hevc_mediacodec' => ['-c:v', encoder, '-b:v', '6M', '-tag:v', 'hvc1'],
      'h264_videotoolbox' => ['-c:v', encoder, '-q:v', '65'],
      _ => ['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '23', '-tune', 'stillimage'],
    },
    '-c:a',
    'aac',
    '-b:a',
    '192k',
    '-shortest',
    '-movflags',
    '+faststart',
    output,
  ];

  /// Reads a local file: with no output ffmpeg prints the input's duration
  /// and streams to stderr and exits with an error (parsed by FfmpegInfoParser).
  static List<String> probe(String input) => ['-hide_banner', '-i', input];

  /// Convert to MP4 / MOV / MKV by copying the first video and audio stream.
  /// [hevcTag] marks HEVC `hvc1` for Apple; [aacAudio] re-encodes only the
  /// audio (when it isn't AAC and the container is MP4 / MOV).
  /// See docs/engine/ffmpeg_recipes.md#convert.
  static List<String> remux({
    required String input,
    required String output,
    bool hevcTag = false,
    bool aacAudio = false,
    bool faststart = false,
  }) => [
    ..._head(input),
    ..._firstStreams,
    '-c',
    'copy',
    if (hevcTag) ...['-tag:v', 'hvc1'],
    if (aacAudio) ...['-c:a', 'aac', '-b:a', '192k'],
    if (faststart) ...['-movflags', '+faststart'],
    output,
  ];

  /// Video → WebM (VP9 + Opus). Slow; only offered when libvpx-vp9 exists.
  static List<String> webm({required String input, required String output}) => [
    ..._head(input),
    ..._firstStreams,
    '-c:v',
    'libvpx-vp9',
    '-crf',
    '32',
    '-b:v',
    '0',
    '-row-mt',
    '1',
    '-c:a',
    'libopus',
    '-b:a',
    '128k',
    output,
  ];

  /// Video / audio → MP3 (best VBR), or → M4A ([copyAac] copies AAC audio as is).
  static List<String> audio({required String input, required String output, required bool mp3, bool copyAac = false}) =>
      [
        ..._head(input),
        '-vn',
        '-map',
        '0:a:0',
        ...switch ((mp3, copyAac)) {
          (true, _) => ['-c:a', 'libmp3lame', '-q:a', '0'],
          (false, true) => ['-c:a', 'copy', '-movflags', '+faststart'],
          (false, false) => ['-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart'],
        },
        output,
      ];

  /// Compress a video to MP4 with [encoder]: downscale to [scaleHeight] (short
  /// side; [portrait] scales the width), then [videoKbps] when aiming for a
  /// size, else the preset's quality ([crf] / [toolboxQuality] / [presetKbps]).
  /// See docs/engine/ffmpeg_recipes.md#compress-video.
  static List<String> compressVideo({
    required String input,
    required String output,
    required String encoder,
    required int crf,
    required int toolboxQuality,
    required int presetKbps,
    required int audioKbps,
    int? scaleHeight,
    bool portrait = false,
    int? videoKbps,
  }) {
    final rate = videoKbps ?? presetKbps;
    final bitrate = ['-b:v', '${rate}k', '-maxrate', '${(rate * 1.5).round()}k', '-bufsize', '${rate * 2}k'];
    return [
      ..._head(input),
      ..._firstStreams,
      if (scaleHeight != null) ...['-vf', 'scale=${portrait ? '$scaleHeight:-2' : '-2:$scaleHeight'}'],
      ...switch (encoder) {
        'hevc_videotoolbox' || 'h264_videotoolbox' => [
          '-c:v',
          encoder,
          if (videoKbps == null) ...['-q:v', '$toolboxQuality'] else ...bitrate,
        ],
        'hevc_mediacodec' => ['-c:v', encoder, ...bitrate],
        _ => [
          '-c:v',
          'libx264',
          '-preset',
          'veryfast',
          if (videoKbps == null) ...['-crf', '$crf'] else ...bitrate,
        ],
      },
      if (encoder.startsWith('hevc')) ...['-tag:v', 'hvc1'],
      '-pix_fmt',
      'yuv420p',
      '-c:a',
      'aac',
      '-b:a',
      '${audioKbps}k',
      '-movflags',
      '+faststart',
      output,
    ];
  }

  /// One image re-encoded as [format] (`jpg`, `png` or `webp`) at [quality]
  /// (1–100), its short side scaled down to [shortSide] (never up). Used on
  /// Windows and Linux, which have no system image encoder plugin.
  /// See docs/engine/ffmpeg_recipes.md#images.
  static List<String> image({
    required String input,
    required String output,
    required String format,
    required int quality,
    int? shortSide,
  }) => [
    '-hide_banner',
    '-nostats',
    '-y',
    '-i',
    input,
    if (shortSide != null) ...[
      '-vf',
      "scale='if(gt(iw,ih),-1,min($shortSide,iw))':'if(gt(iw,ih),min($shortSide,ih),-1)'",
    ],
    ...switch (format) {
      'png' => ['-c:v', 'png'],
      'webp' => ['-c:v', 'libwebp', '-quality', '$quality'],
      // mjpeg's -q:v runs 2 (best) to 31.
      _ => ['-c:v', 'mjpeg', '-q:v', '${(2 + (100 - quality.clamp(0, 100)) * 29 / 100).round()}'],
    },
    '-frames:v',
    '1',
    '-update',
    '1',
    output,
  ];

  /// One frame at [atSeconds] as a 480px-wide JPG for the Library card.
  static List<String> thumbnail({required String input, required String output, required double atSeconds}) => [
    '-hide_banner',
    '-nostats',
    '-y',
    '-ss',
    atSeconds.toStringAsFixed(2),
    '-i',
    input,
    '-frames:v',
    '1',
    '-vf',
    'scale=480:-2',
    '-q:v',
    '4',
    output,
  ];

  /// A part of a video → animated GIF: [fps] frames a second, [width] wide,
  /// with a palette made from the clip itself (two-pass quality in one run).
  /// See docs/engine/ffmpeg_recipes.md#gif.
  static List<String> gifFromVideo({
    required String input,
    required String output,
    required double startSeconds,
    required double durationSeconds,
    required int fps,
    required int width,
  }) => [
    '-hide_banner',
    '-nostats',
    '-progress',
    'pipe:1',
    '-y',
    '-ss',
    startSeconds.toStringAsFixed(3),
    '-t',
    durationSeconds.toStringAsFixed(3),
    '-i',
    input,
    '-vf',
    'fps=$fps,scale=$width:-1:flags=lanczos,$_gifPalette',
    '-loop',
    '0',
    output,
  ];

  /// Numbered frames ([framePattern], `%03d.png` from 001, all the same size)
  /// → animated GIF showing each for [secondsPerImage].
  static List<String> gifFromFrames({
    required String framePattern,
    required String output,
    required double secondsPerImage,
  }) => [
    '-hide_banner',
    '-nostats',
    '-progress',
    'pipe:1',
    '-y',
    '-framerate',
    (1 / secondsPerImage).toStringAsFixed(4),
    '-start_number',
    '1',
    '-i',
    framePattern,
    '-vf',
    _gifPalette,
    '-loop',
    '0',
    output,
  ];

  /// One image fitted inside [width] × [height] on a white canvas (a GIF frame).
  static List<String> fitFrame({
    required String input,
    required String output,
    required int width,
    required int height,
  }) => [
    '-hide_banner',
    '-nostats',
    '-y',
    '-i',
    input,
    '-vf',
    [
      'scale=$width:$height:force_original_aspect_ratio=decrease:flags=lanczos',
      'pad=$width:$height:(ow-iw)/2:(oh-ih)/2:color=white',
      'format=rgb24',
    ].join(','),
    '-frames:v',
    '1',
    '-update',
    '1',
    output,
  ];

  /// Animated GIF → MP4 with [encoder] (even dimensions, yuv420p, faststart).
  static List<String> gifToVideo({required String input, required String output, required String encoder}) => [
    ..._head(input),
    '-vf',
    'scale=trunc(iw/2)*2:trunc(ih/2)*2',
    ..._videoEncoder(encoder),
    '-pix_fmt',
    'yuv420p',
    '-an',
    '-movflags',
    '+faststart',
    output,
  ];

  /// Keep [startSeconds] + [durationSeconds] of a video. With no [encoder] the
  /// streams are copied (fast; the cut lands on keyframes), else re-encoded
  /// with it for a frame-exact cut. Without [sound] only the picture is kept.
  static List<String> trim({
    required String input,
    required String output,
    required double startSeconds,
    required double durationSeconds,
    String? encoder,
    bool sound = true,
  }) => [
    '-hide_banner',
    '-nostats',
    '-progress',
    'pipe:1',
    '-y',
    '-ss',
    startSeconds.toStringAsFixed(3),
    '-i',
    input,
    '-t',
    durationSeconds.toStringAsFixed(3),
    if (sound) ..._firstStreams else ...['-map', '0:v:0', '-an'],
    if (encoder == null) ...[
      '-c',
      'copy',
      '-avoid_negative_ts',
      'make_zero',
    ] else ...[
      ..._videoEncoder(encoder),
      '-pix_fmt',
      'yuv420p',
      if (sound) ...['-c:a', 'aac', '-b:a', '192k'],
    ],
    '-movflags',
    '+faststart',
    output,
  ];

  /// Recolours with a `VideoFilter.matrix`. What's added to a channel goes in
  /// through the alpha, which is always full. The same matrix both ways keeps
  /// the colours a filter doesn't change exactly as they were.
  static String _filtered(List<List<double>> matrix) {
    const channels = ['r', 'g', 'b'];
    const inputs = ['r', 'g', 'b', 'a'];
    final mix = [
      for (final (row, channel) in channels.indexed)
        for (final (column, input) in inputs.indexed) '$channel$input=${matrix[row][column].toStringAsFixed(4)}',
    ].join(':');
    return 'format=yuv420p,scale=in_color_matrix=bt709:in_range=tv,format=rgba,colorchannelmixer=$mix,'
        'scale=out_color_matrix=bt709:out_range=tv,format=yuv420p';
  }

  /// The video editor's timeline → one MP4. Every clip and sound is its own
  /// input, so `-ss` seeks and reordered clips don't pile up in memory.
  ///
  /// [clips] are joined in order; a null `volume` is silent (its input may have
  /// no sound at all). With a [canvas] every clip is cut and scaled to its
  /// `picture` (the whole picture's size as parts of the canvas; `pan` -1 to 1
  /// picks what shows) on black. [evenRate] makes it 30 fps (clips from
  /// different files). A clip with an `overlap` (seconds) comes in over the end
  /// of the one before with its `transition`; that needs a [canvas] and
  /// [evenRate]. Its `filter` is a `VideoFilter.matrix`. [sounds] are mixed on top, `at`
  /// seconds in, and cut where the video ends. [texts] are numbered PNGs laid on
  /// top in order; the last of each stays until `to`. With no [encoder] the first
  /// clip's picture is copied (one whole H.264 / HEVC clip); [hevcTag] then
  /// marks HEVC for Apple. See docs/engine/ffmpeg_recipes.md#tools.
  static List<String> editVideo({
    required List<
      ({
        String path,
        double start,
        double length,
        double? volume,
        ({double width, double height})? picture,
        double panX,
        double panY,
        int quarterTurns,
        bool mirrored,
        List<List<double>>? filter,
        VideoTransition transition,
        double overlap,
      })
    >
    clips,
    required List<({String path, double start, double length, double volume, double at})> sounds,
    List<({String pattern, double rate, double from, double to, int x, int y})> texts = const [],
    required String output,
    required String? encoder,
    ({int width, int height})? canvas,
    bool evenRate = false,
    bool hevcTag = false,
  }) {
    const format = 'aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo';
    final copies = encoder == null;
    final hasSound = sounds.isNotEmpty || clips.any((clip) => clip.volume != null);
    String framed(({double width, double height})? picture, double panX, double panY, List<List<double>>? filter) {
      if (canvas == null || picture == null) {
        return ['scale=trunc(iw/2)*2:trunc(ih/2)*2', if (filter != null) _filtered(filter)].join(',');
      }
      int even(double side) => math.max(1, (side / 2).round()) * 2;
      String part(double value) => value.toStringAsFixed(5);
      final crop = 'iw*${part(math.min(1, 1 / picture.width))}:ih*${part(math.min(1, 1 / picture.height))}';
      final offset = '(iw-ow)*${part((1 + panX) / 2)}:(ih-oh)*${part((1 + panY) / 2)}';
      return [
        'crop=$crop:$offset',
        'scale=${even(canvas.width * math.min(1, picture.width))}:${even(canvas.height * math.min(1, picture.height))}',
        // Before the black bars, which stay black.
        if (filter != null) _filtered(filter),
        'pad=${canvas.width}:${canvas.height}:(ow-iw)/2:(oh-ih)/2',
        'setsar=1',
        if (evenRate) 'fps=30',
        'format=yuv420p',
      ].join(',');
    }

    final base = sounds.isEmpty ? '[a]' : '[base]';
    final graph = [
      for (final (index, clip) in clips.indexed) ...[
        if (!copies)
          [
            '[$index:v:0]setpts=PTS-STARTPTS',
            ..._turns(clip.quarterTurns),
            if (clip.mirrored) 'hflip',
            '${framed(clip.picture, clip.panX, clip.panY, clip.filter)}[v$index]',
          ].join(','),
        // Padded or cut to the picture's length, so later clips stay in sync.
        if (hasSound)
          switch (clip.volume) {
            final volume? =>
              '[$index:a:0]asetpts=PTS-STARTPTS,$format,volume=${_at(volume)},apad,atrim=duration=${_at(clip.length)}[a$index]',
            null => 'anullsrc=r=48000:cl=stereo,atrim=duration=${_at(clip.length)}[a$index]',
          },
      ],
      if (copies)
        '[a0]anull$base'
      else
        ..._joined(
          [for (final clip in clips) (length: clip.length, transition: clip.transition, overlap: clip.overlap)],
          hasSound: hasSound,
          pictureLabel: texts.isEmpty ? '[v]' : '[o0]',
          soundLabel: base,
          width: canvas?.width ?? 0,
        ),
      // The finer timebase first: in its own (one tick a picture) `from` would be rounded.
      for (final (index, text) in texts.indexed) ...[
        '[${clips.length + sounds.length + index}:v:0]format=rgba,settb=AVTB,setpts=PTS-STARTPTS+${_at(text.from)}/TB[t$index]',
        [
          '[o$index][t$index]overlay=x=${text.x}:y=${text.y}:eof_action=repeat',
          ":enable='gte(t,${_at(text.from)})*lt(t,${_at(text.to)})'",
          if (index == texts.length - 1) '[v]' else '[o${index + 1}]',
        ].join(),
      ],
      for (final (index, sound) in sounds.indexed)
        [
          '[${clips.length + index}:a:0]asetpts=PTS-STARTPTS',
          format,
          'volume=${_at(sound.volume)}',
          'adelay=${(sound.at * 1000).round()}:all=1[m$index]',
        ].join(','),
      if (sounds.isNotEmpty)
        [
          base,
          for (var index = 0; index < sounds.length; index++) '[m$index]',
          // Not normalised: the volumes are the user's. The limiter stops clipping.
          'amix=inputs=${sounds.length + 1}:duration=first:dropout_transition=0:normalize=0,',
          'alimiter=limit=0.95:level=0[a]',
        ].join(),
    ].join(';');
    return [
      '-hide_banner',
      '-nostats',
      '-progress',
      'pipe:1',
      '-y',
      for (final clip in clips) ...[
        if (!copies) ...['-ss', _at(clip.start), '-t', _at(clip.length)],
        '-i',
        clip.path,
      ],
      for (final sound in sounds) ...['-ss', _at(sound.start), '-t', _at(sound.length), '-i', sound.path],
      for (final text in texts) ...['-framerate', text.rate.toStringAsFixed(4), '-i', text.pattern],
      '-filter_complex',
      graph,
      '-map',
      if (copies) '0:v:0' else '[v]',
      if (hasSound) ...['-map', '[a]'],
      if (encoder == null) ...[
        '-c:v',
        'copy',
        if (hevcTag) ...['-tag:v', 'hvc1'],
      ] else ...[
        ..._videoEncoder(encoder),
        '-pix_fmt',
        'yuv420p',
      ],
      if (hasSound) ...['-c:a', 'aac', '-b:a', '192k'],
      '-movflags',
      '+faststart',
      output,
    ];
  }

  /// [frames] stills side by side, evenly spread over the video. Only
  /// keyframes are decoded, so it's quick for long videos too.
  static List<String> filmstrip({
    required String input,
    required String output,
    required double durationSeconds,
    required int frames,
  }) => [
    '-hide_banner',
    '-nostats',
    '-y',
    '-skip_frame',
    'nokey',
    '-i',
    input,
    '-an',
    '-vf',
    [
      'fps=$frames/${_at(durationSeconds)}:round=up',
      'scale=-2:96',
      'tpad=stop_mode=clone:stop=$frames',
      'tile=${frames}x1',
    ].join(','),
    '-frames:v',
    '1',
    '-q:v',
    '5',
    '-update',
    '1',
    output,
  ];

  /// The whole sound of [input] as a white waveform on a clear background.
  static List<String> waveform({required String input, required String output}) => [
    '-hide_banner',
    '-nostats',
    '-y',
    '-i',
    input,
    '-filter_complex',
    '[0:a:0]aformat=channel_layouts=mono,showwavespic=s=2400x96:colors=white',
    '-frames:v',
    '1',
    '-update',
    '1',
    output,
  ];

  static String _at(double seconds) => seconds.toStringAsFixed(3);

  /// An image scaled to exactly [width] × [height] with Lanczos, sharpened a
  /// little when [sharpen] (upscales), cropped first to [crop] (`w:h:x:y` in
  /// pixels), then turned [quarterTurns] clockwise and flipped. Saved as
  /// [format] (`jpg`, `png` or `webp`) at [quality].
  static List<String> editImage({
    required String input,
    required String output,
    required String format,
    int quality = 92,
    int? width,
    int? height,
    bool sharpen = false,
    String? crop,
    int quarterTurns = 0,
    bool flipHorizontal = false,
    bool flipVertical = false,
  }) {
    final filters = [
      if (crop != null) 'crop=$crop',
      if (width != null && height != null) 'scale=$width:$height:flags=lanczos',
      if (sharpen) 'unsharp=5:5:0.6:5:5:0.0',
      ..._turns(quarterTurns),
      if (flipHorizontal) 'hflip',
      if (flipVertical) 'vflip',
    ];
    return [
      '-hide_banner',
      '-nostats',
      '-y',
      '-i',
      input,
      if (filters.isNotEmpty) ...['-vf', filters.join(',')],
      ...switch (format) {
        'png' => ['-c:v', 'png'],
        'webp' => ['-c:v', 'libwebp', '-quality', '$quality'],
        _ => ['-c:v', 'mjpeg', '-q:v', '${(2 + (100 - quality.clamp(0, 100)) * 29 / 100).round()}'],
      },
      '-frames:v',
      '1',
      '-update',
      '1',
      output,
    ];
  }

  /// The graph steps that join `[v0]`, `[a0]`, `[v1]`… into
  /// [pictureLabel] and [soundLabel]. Clips between two transitions are joined with hard cuts
  /// first, then each group is blended into what came before.
  static List<String> _joined(
    List<({double length, VideoTransition transition, double overlap})> clips, {
    required bool hasSound,
    required String pictureLabel,
    required String soundLabel,
    required int width,
  }) {
    final groups = <List<int>>[];
    for (final (index, clip) in clips.indexed) {
      if (index == 0 || clip.overlap > 0) {
        groups.add([index]);
      } else {
        groups.last.add(index);
      }
    }
    String cut(List<int> group, String video, String sound) => [
      for (final index in group) ...['[v$index]', if (hasSound) '[a$index]'],
      'concat=n=${group.length}:v=1:a=${hasSound ? 1 : 0}$video',
      if (hasSound) sound,
    ].join();
    if (groups.length == 1) {
      return [cut(groups.single, pictureLabel, soundLabel)];
    }
    final steps = <String>[];
    var length = 0.0;
    for (final (number, group) in groups.indexed) {
      final isLast = number == groups.length - 1;
      steps
        ..add(cut(group, '[c$number]', '[g$number]'))
        // xfade wants one steady rate and time base. The last frame is held a
        // little, in case the picture is shorter than its clip.
        ..add('[c$number]fps=30,settb=AVTB${isLast ? '' : ',tpad=stop_mode=clone:stop_duration=0.5'}[p$number]');
      final (:transition, :overlap, length: _) = clips[group.first];
      if (number > 0) {
        final from = length - overlap;
        final (before, beforeSound) = number == 1 ? ('[p0]', '[g0]') : ('[x${number - 1}]', '[y${number - 1}]');
        steps.add(
          '$before[p$number]${_transition(transition, from: from, seconds: overlap, width: width)}'
          '${isLast ? pictureLabel : '[x$number]'}',
        );
        if (hasSound) {
          steps.add(
            '$beforeSound[g$number]acrossfade=d=${_at(overlap)}:c1=qsin:c2=qsin${isLast ? soundLabel : '[y$number]'}',
          );
        }
        length = from;
      }
      length += group.fold(0, (total, index) => total + clips[index].length);
    }
    return steps;
  }

  /// xfade, plus motion blur or colour shifts while it runs. The preview draws
  /// the same looks in `TransitionPicture`.
  static String _transition(
    VideoTransition transition, {
    required double from,
    required double seconds,
    required int width,
  }) {
    final name = switch (transition) {
      .none || .crossfade || .glitch => 'fade',
      .fadeBlack => 'fadeblack',
      .flash => 'fadewhite',
      .slide || .whip => 'slideleft',
      .wipe => 'wipeleft',
      .slideBack => 'slideright',
      .softWipe => 'smoothleft',
      .swipeUp || .whipUp => 'slideup',
      .swipeDown => 'slidedown',
      .zoom => 'zoomin',
      .blur => 'hblur',
      .circle => 'circleopen',
      .clock => 'radial',
      .doors => 'vertopen',
      .shutter => 'horzopen',
      .iris => 'circlecrop',
      .box => 'rectcrop',
      .squeeze => 'squeezeh',
      .blinds => 'hlslice',
      .grey => 'fadegrays',
    };
    String during(double start, double end) => 'between(t,${_at(from + seconds * start)},${_at(from + seconds * end)})';
    final blur = math.max(1, (width * 0.03).round());
    final shift = math.min(255, math.max(2, (width * 0.03).round()));
    return [
      'xfade=transition=$name:duration=${_at(seconds)}:offset=${_at(from)}',
      if (transition == .whipUp) ...[
        "avgblur=sizeX=1:sizeY=$blur:enable='${during(0.1, 0.9)}'",
        "avgblur=sizeX=1:sizeY=$blur:enable='${during(0.25, 0.75)}'",
      ],
      if (transition == .whip) ...[
        "avgblur=sizeX=$blur:sizeY=1:enable='${during(0.1, 0.9)}'",
        "avgblur=sizeX=$blur:sizeY=1:enable='${during(0.25, 0.75)}'",
      ],
      if (transition == .glitch) ...[
        "chromashift=cbh=$shift:crh=-$shift:enable='${during(0, 0.2)}+${during(0.45, 0.65)}'",
        "chromashift=cbh=-$shift:crh=$shift:enable='${during(0.25, 0.4)}+${during(0.75, 0.95)}'",
      ],
    ].join(',');
  }

  /// The filters that turn a picture [quarterTurns] clockwise.
  static List<String> _turns(int quarterTurns) => switch (quarterTurns % 4) {
    1 => const ['transpose=1'],
    2 => const ['transpose=1', 'transpose=1'],
    3 => const ['transpose=2'],
    _ => const [],
  };

  // One palette for the whole clip: far fewer bands than ffmpeg's default GIF colours.
  static const _gifPalette = 'split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5';

  /// The video encoder arguments for [encoder] at good quality.
  static List<String> _videoEncoder(String encoder) => switch (encoder) {
    'hevc_videotoolbox' => ['-c:v', encoder, '-q:v', '65', '-tag:v', 'hvc1'],
    'hevc_mediacodec' => ['-c:v', encoder, '-b:v', '8M', '-tag:v', 'hvc1'],
    'h264_videotoolbox' => ['-c:v', encoder, '-q:v', '65'],
    _ => ['-c:v', 'libx264', '-preset', 'veryfast', '-crf', '23'],
  };

  static List<String> _head(String input) => ['-hide_banner', '-nostats', '-progress', 'pipe:1', '-y', '-i', input];

  // Subtitles and cover art often can't go into the new container.
  static const _firstStreams = ['-map', '0:v:0', '-map', '0:a:0?'];

  static String _hevcBitrate(int? height) => switch (height ?? 2160) {
    >= 2000 => '20M',
    >= 1400 => '12M',
    _ => '8M',
  };
}
