# Routing

> Status: built. File: `lib/routing/routes.dart` (generated `routes.gr.dart`).

`auto_route` with one shell route for the four tabs. Only Views navigate (`context.router` / `context.tabsRouter`): notifiers set state and the View decides. There is no navigation client outside the widget tree.

## Route Tree

```mermaid
flowchart TD
    Root["HomeShellRoute '/' (bottom nav / sidebar)"]
    Root --> D["DownloadRoute 'download' (tab 1, initial)"]
    Root --> L["LibraryRoute 'library' (tab 2)"]
    Root --> T["ToolsRoute 'tools' (tab 3, hub)"]
    Root --> S["SettingsRoute 'settings' (tab 4)"]
    V["MediaViewerRoute '/viewer' (full screen: video / audio / photo / PDF pager)"]
    P["LibraryPostRoute '/library/post' (one grouped post)"]
    C["ConvertRoute '/tools/convert' (Convert & Compress)"]
    E["VideoEditorRoute '/tools/video-editor'"]
    F["PdfEditorRoute '/tools/pdf-editor'"]
    M["GifMakerRoute '/tools/gif'"]
    O["ToolRoute '/tools/tool' (the image editor)"]
    Y["SystemRoute '/settings/system' (device stats)"]
    K["CookiesRoute '/settings/cookies'"]
    A["AboutRoute '/settings/about' (rights notice, versions, licenses)"]
    G["DesignGalleryRoute '/design-gallery' (debug builds only)"]
```

- The shell is an `AutoTabsRouter` over `DownloadRoute`, `LibraryRoute`, `ToolsRoute`, `SettingsRoute` (order matches `NavDestination` in `lib/ui/features/home/models/nav_destination.dart`). Switching tabs keeps each tab's state.
- `MediaViewerRoute`, `LibraryPostRoute`, `ConvertRoute`, `VideoEditorRoute`, `PdfEditorRoute`, `GifMakerRoute`, `ToolRoute`, `SystemRoute`, `CookiesRoute`, `AboutRoute` and `DesignGalleryRoute` are top-level routes, pushed **above** the shell (full screen, no nav bar).
- `MediaViewerRoute(initialId:, ids:)` takes the tapped item's id plus the ids to page through (the visible single items of the Library, the items of one post on its post page, or one finished job's / tool's result), so you can swipe to the next item. It's opened from the Library grid and from a finished job card on Download.
- `CookiesRoute` is pushed from Settings → Cookies and from the **Cookies** button on a failed job card; `AboutRoute` from Settings → About; `SystemRoute` from Settings → This device.
- `DesignGalleryRoute` is registered in every build, but its Settings entry is shown only when `kDebugMode`.
- The **preview** after pasting is an inline card on the Download screen, not a route or sheet: closing it also clears the link field, and switching tabs keeps it open.
- `LibraryPostRoute(groupId:)` is pushed when a grouped card is tapped in the Library, and from a tool's **Open** when it made several files.
- `ConvertRoute` is pushed from the Tools hub's **Convert & compress** card, and by a Library item's **Convert** action after `ConvertSourceNotifier.pickFromLibrary(id)` (so it opens with that item chosen). It takes no arguments.
- `VideoEditorRoute`, `PdfEditorRoute`, `GifMakerRoute` and `ToolRoute(tool:)` are pushed from the cards on the Tools hub (`ToolCard.route`).

## Guards

None: no login, no roles. The one-time rights notice is a dialog shown by the shell after the first frame, not a guard (see [App Startup](../architecture/app_startup.md#one-time-rights-notice)).

## Keyboard Shortcuts

Only inside the [video and PDF editors](../features/tools.md#editors). There are no app-wide shortcuts or macOS menu items.
