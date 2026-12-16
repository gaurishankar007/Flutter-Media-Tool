import 'package:flutter/scheduler.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';

/// The preview player for [edit], following its changes and disposed with the widget.
EditorPlayback useEditorPlayback(VideoEdit edit) {
  final vsync = useSingleTickerProvider();
  final playback = useMemoized(() => EditorPlayback(vsync));
  useEffect(() => playback.dispose, [playback]);
  useEffect(() {
    // After the frame: updating notifies widgets that are still building now.
    SchedulerBinding.instance.addPostFrameCallback((_) => playback.update(edit));
    return null;
  }, [edit]);
  return playback;
}
