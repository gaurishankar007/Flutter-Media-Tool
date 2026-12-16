/// What a tool takes as input; decides the pickers' filters and which Library
/// items it offers. See docs/features/tools.md.
enum ToolInput {
  images({'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif', 'bmp'}),

  /// What the PDF editor makes pages of.
  pages({'pdf', 'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif', 'bmp'}),
  video({'mp4', 'mov', 'm4v', 'mkv', 'webm', 'avi', '3gp'}),
  gif({'gif'}),
  audio({'mp3', 'm4a', 'aac', 'opus', 'ogg', 'wav', 'flac'});

  new(this.extensions);

  /// Lower-case file extensions this input accepts.
  final Set<String> extensions;
}
