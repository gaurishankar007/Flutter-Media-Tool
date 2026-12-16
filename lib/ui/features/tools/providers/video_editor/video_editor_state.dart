part of 'video_editor_notifier.dart';

final class const VideoEditorState({
  final VideoEdit edit = const VideoEdit(),

  /// The clip or text being edited, in any lane.
  final String? selectedId,

  /// Earlier and undone edits, latest last.
  final List<VideoEdit> undo = const [],
  final List<VideoEdit> redo = const [],

  /// Timeline pictures by source path.
  final Map<String, TimelineArt> art = const {},
  super.status,
  super.message,
}) extends BaseState {
  bool get isReading => status == .loading;

  bool get isEmpty => edit.video.isEmpty;

  (TimelineLane, TimelineClip)? get selected => edit.find(selectedId);

  /// The text being edited; then nothing is [selected].
  TextOverlay? get selectedText => edit.texts.where((text) => text.id == selectedId).firstOrNull;

  /// What Save runs; null until there's a video and something changed.
  EditVideoRequest? get request {
    final request = EditVideoRequest(edit: edit);
    return isEmpty || request.changesNothing ? null : request;
  }

  /// Where Add audio puts a sound: the selected audio lane, else the first
  /// empty one.
  TimelineLane get audioTarget => switch (selected) {
    (final lane, _) when lane.isAudio => lane,
    _ => TimelineLane.audioLanes.where((lane) => edit.lane(lane).isEmpty).firstOrNull ?? .audio1,
  };

  VideoEditorState copyWith({
    VideoEdit? edit,
    ValueGetter<String?>? selectedId,
    List<VideoEdit>? undo,
    List<VideoEdit>? redo,
    Map<String, TimelineArt>? art,
    StateStatus? status,
    StateMessage? message,
  }) => VideoEditorState(
    edit: edit ?? this.edit,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    undo: undo ?? this.undo,
    redo: redo ?? this.redo,
    art: art ?? this.art,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [edit, selectedId, undo, redo, art, ...super.props];
}
