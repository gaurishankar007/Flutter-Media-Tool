// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i17;
import 'package:collection/collection.dart' as _i19;
import 'package:material_ui/material_ui.dart' as _i18;
import 'package:media_tool/ui/features/convert/views/convert/convert_screen.dart'
    as _i2;
import 'package:media_tool/ui/features/download/views/download/download_screen.dart'
    as _i5;
import 'package:media_tool/ui/features/home/views/home_shell/home_shell_screen.dart'
    as _i7;
import 'package:media_tool/ui/features/library/views/library/library_screen.dart'
    as _i9;
import 'package:media_tool/ui/features/library/views/library_post/library_post_screen.dart'
    as _i8;
import 'package:media_tool/ui/features/library/views/media_viewer/media_viewer_screen.dart'
    as _i10;
import 'package:media_tool/ui/features/settings/views/about/about_screen.dart'
    as _i1;
import 'package:media_tool/ui/features/settings/views/cookies/cookies_screen.dart'
    as _i3;
import 'package:media_tool/ui/features/settings/views/design_gallery/design_gallery_screen.dart'
    as _i4;
import 'package:media_tool/ui/features/settings/views/settings/settings_screen.dart'
    as _i12;
import 'package:media_tool/ui/features/system/views/system/system_screen.dart'
    as _i13;
import 'package:media_tool/ui/features/tools/models/tool.dart' as _i20;
import 'package:media_tool/ui/features/tools/views/gif_maker/gif_maker_screen.dart'
    as _i6;
import 'package:media_tool/ui/features/tools/views/pdf_editor/pdf_editor_screen.dart'
    as _i11;
import 'package:media_tool/ui/features/tools/views/tool/tool_screen.dart'
    as _i14;
import 'package:media_tool/ui/features/tools/views/tools/tools_screen.dart'
    as _i15;
import 'package:media_tool/ui/features/tools/views/video_editor/video_editor_screen.dart'
    as _i16;

/// generated route for
/// [_i1.AboutScreen]
class AboutRoute extends _i17.PageRouteInfo<void> {
  const AboutRoute({List<_i17.PageRouteInfo>? children})
    : super(AboutRoute.name, initialChildren: children);

  static const String name = 'AboutRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i1.AboutScreen();
    },
  );
}

/// generated route for
/// [_i2.ConvertScreen]
class ConvertRoute extends _i17.PageRouteInfo<void> {
  const ConvertRoute({List<_i17.PageRouteInfo>? children})
    : super(ConvertRoute.name, initialChildren: children);

  static const String name = 'ConvertRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i2.ConvertScreen();
    },
  );
}

/// generated route for
/// [_i3.CookiesScreen]
class CookiesRoute extends _i17.PageRouteInfo<void> {
  const CookiesRoute({List<_i17.PageRouteInfo>? children})
    : super(CookiesRoute.name, initialChildren: children);

  static const String name = 'CookiesRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i3.CookiesScreen();
    },
  );
}

/// generated route for
/// [_i4.DesignGalleryScreen]
class DesignGalleryRoute extends _i17.PageRouteInfo<void> {
  const DesignGalleryRoute({List<_i17.PageRouteInfo>? children})
    : super(DesignGalleryRoute.name, initialChildren: children);

  static const String name = 'DesignGalleryRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i4.DesignGalleryScreen();
    },
  );
}

/// generated route for
/// [_i5.DownloadScreen]
class DownloadRoute extends _i17.PageRouteInfo<void> {
  const DownloadRoute({List<_i17.PageRouteInfo>? children})
    : super(DownloadRoute.name, initialChildren: children);

  static const String name = 'DownloadRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i5.DownloadScreen();
    },
  );
}

/// generated route for
/// [_i6.GifMakerScreen]
class GifMakerRoute extends _i17.PageRouteInfo<void> {
  const GifMakerRoute({List<_i17.PageRouteInfo>? children})
    : super(GifMakerRoute.name, initialChildren: children);

  static const String name = 'GifMakerRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i6.GifMakerScreen();
    },
  );
}

/// generated route for
/// [_i7.HomeShellScreen]
class HomeShellRoute extends _i17.PageRouteInfo<void> {
  const HomeShellRoute({List<_i17.PageRouteInfo>? children})
    : super(HomeShellRoute.name, initialChildren: children);

  static const String name = 'HomeShellRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i7.HomeShellScreen();
    },
  );
}

/// generated route for
/// [_i8.LibraryPostScreen]
class LibraryPostRoute extends _i17.PageRouteInfo<LibraryPostRouteArgs> {
  LibraryPostRoute({
    _i18.Key? key,
    required String groupId,
    List<_i17.PageRouteInfo>? children,
  }) : super(
         LibraryPostRoute.name,
         args: LibraryPostRouteArgs(key: key, groupId: groupId),
         initialChildren: children,
       );

  static const String name = 'LibraryPostRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LibraryPostRouteArgs>();
      return _i8.LibraryPostScreen(key: args.key, groupId: args.groupId);
    },
  );
}

class LibraryPostRouteArgs {
  const LibraryPostRouteArgs({this.key, required this.groupId});

  final _i18.Key? key;

  final String groupId;

  @override
  String toString() {
    return 'LibraryPostRouteArgs{key: $key, groupId: $groupId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LibraryPostRouteArgs) return false;
    return key == other.key && groupId == other.groupId;
  }

  @override
  int get hashCode => key.hashCode ^ groupId.hashCode;
}

/// generated route for
/// [_i9.LibraryScreen]
class LibraryRoute extends _i17.PageRouteInfo<void> {
  const LibraryRoute({List<_i17.PageRouteInfo>? children})
    : super(LibraryRoute.name, initialChildren: children);

  static const String name = 'LibraryRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i9.LibraryScreen();
    },
  );
}

/// generated route for
/// [_i10.MediaViewerScreen]
class MediaViewerRoute extends _i17.PageRouteInfo<MediaViewerRouteArgs> {
  MediaViewerRoute({
    _i18.Key? key,
    required String initialId,
    required List<String> ids,
    List<_i17.PageRouteInfo>? children,
  }) : super(
         MediaViewerRoute.name,
         args: MediaViewerRouteArgs(key: key, initialId: initialId, ids: ids),
         initialChildren: children,
       );

  static const String name = 'MediaViewerRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<MediaViewerRouteArgs>();
      return _i10.MediaViewerScreen(
        key: args.key,
        initialId: args.initialId,
        ids: args.ids,
      );
    },
  );
}

class MediaViewerRouteArgs {
  const MediaViewerRouteArgs({
    this.key,
    required this.initialId,
    required this.ids,
  });

  final _i18.Key? key;

  final String initialId;

  final List<String> ids;

  @override
  String toString() {
    return 'MediaViewerRouteArgs{key: $key, initialId: $initialId, ids: $ids}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MediaViewerRouteArgs) return false;
    return key == other.key &&
        initialId == other.initialId &&
        const _i19.ListEquality<String>().equals(ids, other.ids);
  }

  @override
  int get hashCode =>
      key.hashCode ^
      initialId.hashCode ^
      const _i19.ListEquality<String>().hash(ids);
}

/// generated route for
/// [_i11.PdfEditorScreen]
class PdfEditorRoute extends _i17.PageRouteInfo<void> {
  const PdfEditorRoute({List<_i17.PageRouteInfo>? children})
    : super(PdfEditorRoute.name, initialChildren: children);

  static const String name = 'PdfEditorRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i11.PdfEditorScreen();
    },
  );
}

/// generated route for
/// [_i12.SettingsScreen]
class SettingsRoute extends _i17.PageRouteInfo<void> {
  const SettingsRoute({List<_i17.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i12.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i13.SystemScreen]
class SystemRoute extends _i17.PageRouteInfo<void> {
  const SystemRoute({List<_i17.PageRouteInfo>? children})
    : super(SystemRoute.name, initialChildren: children);

  static const String name = 'SystemRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i13.SystemScreen();
    },
  );
}

/// generated route for
/// [_i14.ToolScreen]
class ToolRoute extends _i17.PageRouteInfo<ToolRouteArgs> {
  ToolRoute({
    _i18.Key? key,
    required _i20.Tool tool,
    List<_i17.PageRouteInfo>? children,
  }) : super(
         ToolRoute.name,
         args: ToolRouteArgs(key: key, tool: tool),
         initialChildren: children,
       );

  static const String name = 'ToolRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ToolRouteArgs>();
      return _i14.ToolScreen(key: args.key, tool: args.tool);
    },
  );
}

class ToolRouteArgs {
  const ToolRouteArgs({this.key, required this.tool});

  final _i18.Key? key;

  final _i20.Tool tool;

  @override
  String toString() {
    return 'ToolRouteArgs{key: $key, tool: $tool}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ToolRouteArgs) return false;
    return key == other.key && tool == other.tool;
  }

  @override
  int get hashCode => key.hashCode ^ tool.hashCode;
}

/// generated route for
/// [_i15.ToolsScreen]
class ToolsRoute extends _i17.PageRouteInfo<void> {
  const ToolsRoute({List<_i17.PageRouteInfo>? children})
    : super(ToolsRoute.name, initialChildren: children);

  static const String name = 'ToolsRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i15.ToolsScreen();
    },
  );
}

/// generated route for
/// [_i16.VideoEditorScreen]
class VideoEditorRoute extends _i17.PageRouteInfo<void> {
  const VideoEditorRoute({List<_i17.PageRouteInfo>? children})
    : super(VideoEditorRoute.name, initialChildren: children);

  static const String name = 'VideoEditorRoute';

  static _i17.PageInfo page = _i17.PageInfo(
    name,
    builder: (data) {
      return const _i16.VideoEditorScreen();
    },
  );
}
