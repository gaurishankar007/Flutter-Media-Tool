/// Every user-facing string the app writes itself.
///
/// Bump [kMessagesVersion] and add a changelog line to a message's doc comment
/// when its wording changes or it's removed. See docs/core/app_messages.md.
library;

import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/domain/models/video_filter.dart';

/// 2: removed DownloadMessages.engineComing (the engine exists now).
/// 3: EngineMessages.needsLogin and botCheck point to cookies; SettingsMessages engine and
///    cookies tiles reworded (cookiesBody, engineBody), defaultQuality →
///    defaultVideoQuality.
/// 4: EngineMessages.noVideo no longer says photos are coming; added photo post
///    strings (DownloadMessages photos…, ExtractorMessages).
/// 5: removed EngineMessages.notOnThisPlatform (Android, iOS and macOS all have
///    engines now); removed duplicates DownloadMessages.retry (use
///    CommonMessages.retry) and ExtractorMessages.network (use EngineMessages.network);
///    removed CommonMessages.comingSoon (every feature is built).
/// 6: added NavMessages.system (System is a tab now); removed SystemMessages.openSystem.
/// 7: added DesignGalleryMessages toast demo strings, ConvertMessages.savePhotosShort /
///    saveFilesShort, LibraryMessages.loadFailed, SystemMessages.unavailableTitle / Body.
/// 8: added SystemMessages storage and battery strings.
/// 9: added SystemMessages.batteryCycles and batteryHealthWithPercent.
/// 10: added SystemMessages hardware rows (battery capacity, CPU, GPU, RAM, drive),
///     cpuInfoBody / gpuInfoBody and speed test strings.
/// 11: CookiesMessages.browserBody no longer names macOS (Windows and Linux read browsers too).
/// 12: added DownloadMessages.addedToLibrary / closePreview and ConvertMessages.addedToLibrary
///     (toasts that say where finished files go).
/// 13: Convert tab became Tools: removed NavMessages.convert, added NavMessages.tools and
///     ToolsMessages; added LibraryMessages.documents and post page strings,
///     SettingsMessages.storageDocuments.
/// 14: Trim keeps or removes several clips: reworded ToolsMessages.trimVideoBody; added clip, preview,
///     trim mode and ToolsMessages.partHint strings. Removed LibraryMessages.postSaveToFilesHint and
///     ConvertMessages.change (a picked file now has a close button: CommonMessages.remove).
/// 15: added YouTube playlist / channel strings (DownloadMessages.loadingList, emptyList, list groups,
///     downloadList, addedMany, …).
/// 16: added Save to folder strings (LibraryMessages.saveToFolder, savedToFolder, saveAllToFolder) and
///     DownloadMessages.estimatedSize (playlist / channel size estimate).
/// 17: added EngineMessages.downloadEndedEarly / convertEndedEarly (files cut short) and
///     NotificationMessages (job notifications).
/// 18: added DownloadMessages.playsOnIphone (compact iPhone option on Android, Windows and Linux)
///     and the Recent previews strings (DownloadMessages.recent, openedAgo, …).
/// 19: Trim video and Mute video became the Video editor: removed their cards and clip strings from
///     ToolsMessages, added editVideo, the editor's lanes, tools and save sheet, and audio picking.
/// 20: the seven PDF tools became the PDF editor: removed their cards, start buttons, mergedTitle,
///     pagesHint, notLocked and lockedPdf's advice; added editPdf, its tools and save sheet.
///     Both editors: startOver became exitEditor. Video editor: added frame, shapes and zoom.
/// 21: System moved into Settings: removed NavMessages.system, added SettingsMessages.device / systemBody.
///     Tools is one grid: removed its sections and convertBody, added a short text per card and gifMaker.
///     Resize image and Rotate & crop became the Image editor: removed resizeImage, resizeImageBody, resize.
///     Pasted links open their preview by themselves: DownloadMessages.preview is only its header now.
/// 22: the video editor turns and flips clips: added ToolsMessages.mirrorClip / flipClip, reworded selectHint.
///     Added transitions between clips (ToolsMessages.transition, its looks and notes) and texts on the
///     video (ToolsMessages.addText, text…), and SystemMessages.usageNote.
///     Added filters (ToolsMessages.filter, filterName, …).
const kMessagesVersion = 22;

/// System notifications for running and finished jobs.
abstract final class NotificationMessages {
  /// The ongoing notification's status line (Android).
  static const waiting = 'Waiting';
  static const downloading = 'Downloading';
  static const converting = 'Converting';
  static const working = 'Working';
  static const saving = 'Saving';

  /// Sent when a job ends while the app isn't on screen. The body is the job's title.
  static const downloadDone = 'Download finished';
  static const downloadFailed = 'Download failed';
  static const convertDone = 'Conversion finished';
  static const convertFailed = 'Conversion failed';
  static String toolDone(String tool) => '$tool finished';
  static String toolFailed(String tool) => '$tool failed';
  static String failedBody(String title, String reason) => '$title: $reason';

  /// Notification channel and click action names (Android, Linux).
  static const resultsChannel = 'Finished jobs';
  static const resultsChannelBody = 'When a download, conversion or tool finishes or fails';
  static const open = 'Open';
}

abstract final class CommonMessages {
  /// Fallback for any failure without a clearer message.
  static const genericError = 'Something went wrong. Please try again.';

  /// Storage failures (FileSystemErrorTranslator).
  static const noSpace = 'Not enough storage on this device.';
  static const storageError = "Couldn't read or write the file.";

  /// Button: retry a failed action.
  static const retry = 'Retry';

  /// Button: confirm a dialog.
  static const ok = 'OK';

  /// Buttons and semantic labels shared by dialogs, sheets and cards.
  static const cancel = 'Cancel';
  static const close = 'Close';
  static const back = 'Back';
  static const share = 'Share';
  static const remove = 'Remove';
  static const delete = 'Delete';
  static const moreActions = 'More actions';
  static const selectAll = 'Select all';
  static const selectNone = 'Select none';

  /// ErrorState default title.
  static const errorTitle = "That didn't work";
}

abstract final class JobStageMessages {
  /// StageLabel text for each job stage.
  static const queued = 'Queued';
  static const downloading = 'Downloading';
  static const processing = 'Processing';
  static const saving = 'Saving';
  static const done = 'Done';
  static const failed = 'Failed';
  static const cancelled = 'Cancelled';

  /// Semantic label of a job card's cancel button.
  static const cancelJob = 'Cancel download';
}

abstract final class SavedPromptMessages {
  /// "Saved. Remove from app?" prompt after a confirmed Save to Photos / Files.
  /// {place} is [photos] or [files].
  static String title(String place) => 'Saved to $place';
  static String body(String place) => "It's safe in $place now. Remove the copy in this app to free up space?";
  static const photos = 'Photos';
  static const files = 'Files';
  static const removeFromApp = 'Remove from app';
  static const keep = 'Keep';
  static const dontAskAgain = "Don't ask again";
}

abstract final class NavMessages {
  /// Bottom nav / sidebar tab labels.
  static const download = 'Download';
  static const library = 'Library';
  static const tools = 'Tools';
  static const settings = 'Settings';
}

abstract final class StartupMessages {
  /// StartupErrorApp: initialisation failed.
  static const startupFailedTitle = "The app couldn't start";
  static const startupFailedBody =
      'Something went wrong while preparing the app. Try again, and reinstall if it keeps happening.';

  /// One-time rights notice dialog, shown on first launch and from Settings → About.
  static const rightsTitle = 'Before you start';
  static const rightsBody =
      "Only download videos, music and photos you have the right to save, such as your own posts or content the owner allows you to keep. You're responsible for what you download.\n\nEverything stays on this device: no account, no uploads, no tracking.";
  static const rightsAccept = 'I understand';
}

abstract final class DownloadMessages {
  /// Download screen header.
  static const title = 'Paste a link';
  static const subtitle = 'Videos, music and photos from your favourite sites, saved right here.';

  /// LinkField placeholder.
  static const linkHint = 'https://…';

  /// LinkField: Paste button and its semantic label.
  static const paste = 'Paste';
  static const clearLink = 'Clear link';

  /// LinkField: clipboard has no URL.
  static const clipboardEmpty = 'Copy a link first, then tap Paste.';

  /// Hint under LinkField: URL isn't from a supported site.
  static const unsupportedLink = "This link isn't from a supported site.";

  /// Hint under LinkField: text isn't a URL.
  static const notALink = "That doesn't look like a link.";

  /// Hint under LinkField: supported site detected. {site} is the site name.
  static String recognised(String site) => '$site link';

  /// Header of the preview, which opens by itself for a recognised link.
  static const preview = 'Preview';

  /// Preview sheet.
  static const preparingEngine = 'Getting the download engine ready…';
  static const preparingEngineBody = 'The first start takes a few seconds.';
  static const loadingPreview = 'Looking up the link…';
  static const video = 'Video';
  static const audio = 'Audio';
  static const photos = 'Photos';

  /// Preview: photo selection. {selected} of {total} items chosen.
  static String photosSelected(int selected, int total) => '$selected of $total selected';
  static const slideshowVideo = 'Save as video';
  static const slideshowVideoBody = 'One MP4 with the photos and the post’s music';

  /// Download button for a photo post. {count} chosen items.
  static String downloadPhotos(int count, {bool allPhotos = true}) => switch (count) {
    0 => 'Choose at least one',
    1 => allPhotos ? 'Download 1 photo' : 'Download 1 item',
    _ => allPhotos ? 'Download $count photos' : 'Download $count items',
  };

  /// Job card detail of a photo post. {count} items.
  static String photoCount(int count) => count == 1 ? '1 photo' : '$count photos';
  static String itemCount(int count) => count == 1 ? '1 item' : '$count items';
  static const quality = 'Quality';
  static const best = 'Best';
  static String resolution(int pixels) => switch (pixels) {
    2160 => '4K',
    _ => '${pixels}p',
  };
  static String kbps(int kbps) => '$kbps kbps';
  /// Android, Windows, Linux: opt into iPhone-compatible video on the preview.
  static const playsOnIphone = 'Plays on iPhone';
  static const reencodeHint = 'This quality is converted for iPhone after downloading, which takes a while on a phone.';
  static String download(String? size) => size == null ? 'Download' : 'Download · $size';

  /// Preview: semantic label of the ▶ on the thumbnail, and its failure.
  static const playPreview = 'Play preview';
  static const previewFailed = "The preview can't be played. You can still download it.";

  /// Toast after Download is tapped in the preview.
  static const added = 'Added to downloads';

  /// Toast when a download finishes.
  static const addedToLibrary = 'Downloaded and added to your Library';

  /// The preview card's close button.
  static const closePreview = 'Close preview';

  /// Job list sections and actions.
  static const inProgress = 'In progress';
  static const finished = 'Finished';
  static const clearFinished = 'Clear finished';
  static const dismiss = 'Dismiss';
  static const waiting = 'Waiting…';
  static const merging = 'Merging video and audio';
  static const extractingAudio = 'Converting to MP3';
  static const convertingForIphone = 'Converting for iPhone';
  static const finishing = 'Finishing up';
  static const convertingPhotos = 'Converting photos to JPG';
  static const makingSlideshow = 'Making the video';
  static const saving = 'Saving to your library';

  /// Job card numbers. {percent} 0–100.
  static String percent(int percent) => '$percent%';
  static String etaSeconds(int seconds) => '$seconds s left';
  static String etaMinutes(int minutes) => '$minutes min left';

  /// Remove dialog on a finished job.
  static const removeTitle = 'Remove from app?';
  static const removeBody = 'The file will be deleted from the app. Copies you saved to Photos or Files stay.';

  /// A job that was running when the app was closed.
  static const interrupted = 'The app was closed during this download.';

  /// Queue section header and empty state.
  static const downloads = 'Downloads';
  static const emptyTitle = 'No downloads yet';
  static const emptyBody = 'Paste a link above to get started. Finished downloads show up here, ready to share.';

  /// Recent previews section on the Download screen.
  static const recent = 'Recent';
  static const clearRecent = 'Clear';
  static const removeRecent = 'Remove from recent';
  static const showLessRecent = 'Show less';
  static String showAllRecent(int count) => 'Show all ($count)';

  /// Recent preview row: when it was last opened. {date} is used after a week.
  static String openedAgo(Duration since, String date) => switch (since) {
    Duration(inMinutes: < 1) => 'Just now',
    Duration(inHours: < 1) => '${since.inMinutes} min ago',
    Duration(inDays: < 1) => '${since.inHours} h ago',
    Duration(inDays: 1) => 'Yesterday',
    Duration(inDays: < 7) => '${since.inDays} days ago',
    _ => date,
  };

  /// Preview of a YouTube playlist or channel: loading, and a link with nothing to download.
  static const loadingList = 'Reading the list of videos…';
  static const loadingListBody = 'Big channels can take a few minutes.';
  static const emptyList = 'No videos to download were found at this link.';

  /// Playlist / channel header: {count} videos in the list.
  static String videoCount(int count) => count == 1 ? '1 video' : '$count videos';

  /// Playlist / channel: {selected} of {total} videos chosen, and their total length.
  static String listSelected(int selected, int total) => '$selected of $total selected';

  /// Playlist / channel: estimated size of the chosen videos, e.g. "about 4.2 GB".
  /// [partial]: some lengths are unknown (Shorts), so "about 4.2 GB+".
  static String estimatedSize(String size, {required bool partial}) => partial ? 'about $size+' : 'about $size';

  /// A total length, e.g. "3 h 20 min", "45 min", "under a minute".
  static String totalLength(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return switch ((hours, minutes)) {
      (0, 0) => 'under a minute',
      (0, _) => '$minutes min',
      (_, 0) => '$hours h',
      _ => '$hours h $minutes min',
    };
  }

  /// Playlist / channel groups. Videos are split by length.
  static const listVideos = 'Videos';
  static const under1Minute = 'Under 1 min';
  static const upTo5Minutes = '1–5 min';
  static const upTo30Minutes = '5–30 min';
  static const upTo1Hour = '30–60 min';
  static const upTo3Hours = '1–3 hours';
  static const upTo4Hours = '3–4 hours';
  static const over4Hours = 'Over 4 hours';
  static const unknownLength = 'Length unknown';
  static const shorts = 'Shorts';
  static const liveStreams = 'Past live streams';

  /// A group's expand button (semantic label).
  static const showVideos = 'Show videos';
  static const hideVideos = 'Hide videos';

  /// Under an expanded group's first rows. {count} more rows to show.
  static String showMore(int count) => 'Show $count more';

  /// Playlist / channel quality: a cap, since each video has its own qualities.
  static const listQualityHint = 'Videos without this quality download at their best below it.';
  static const listReencodeHint =
      'Videos without an iPhone-ready format at this quality are converted after downloading, which takes a while on a phone.';

  /// Download button of a playlist / channel. {count} chosen videos.
  static String downloadList(int count, {required bool audio}) => switch (count) {
    0 => 'Choose at least one',
    1 => audio ? 'Download 1 as MP3' : 'Download 1 video',
    _ => audio ? 'Download $count as MP3' : 'Download $count videos',
  };

  /// Toast after a playlist / channel download is added. {count} downloads.
  static String addedMany(int count) => 'Added $count downloads';
}

abstract final class EngineMessages {
  /// Engine failures (EngineErrors), most specific first.
  static const botCheck = 'YouTube wants a sign-in. Import YouTube cookies in Settings, or try again later.';
  static const needsLogin = 'This post needs you to be logged in. Import cookies for this site in Settings.';
  static const unsupported = 'This link isn’t something that can be downloaded.';

  /// 4: no longer says photo downloads are coming.
  static const noVideo = 'This post has no video.';
  static const unavailable = 'This video isn’t available. It may have been removed or made private.';
  static const formatUnavailable = 'That quality isn’t available for this video. Try another one.';
  static const forbidden = 'The site refused the download. Try again in a little while.';
  static const network = 'Couldn’t reach the site. Check your internet connection and try again.';
  static const convertFailed = 'Converting the video failed. Try again, or turn off iPhone-compatible.';
  static const failed = 'The download failed. Try again; if it keeps failing, the site may have changed.';

  /// 17: a finished file shorter than the video (cut off, e.g. when the app left the screen).
  static const downloadEndedEarly = 'The download stopped before the end of the video. Try again.';
  static const convertEndedEarly =
      'Converting stopped before the end of the video. Keep the app open while it converts, then try again.';

  /// Engine init failed.
  static const initFailed = 'The download engine couldn’t start.';

  /// The site changed and yt-dlp can't read it any more.
  static const extractorBroken = 'The site changed. Update the download engine, then try again.';

  /// Job card actions for the two failures above that have a fix.
  static const updateEngine = 'Update engine';
  static const importCookies = 'Cookies';

  /// Update and update-check results.
  static const updateFailed = 'Couldn’t update the download engine. Check your connection and try again.';
  static const checkFailed = 'Couldn’t check for engine updates. Check your connection and try again.';
  static const upToDate = 'The download engine is already up to date.';
  static String updated(String version) => 'Download engine updated to $version.';
}

abstract final class ExtractorMessages {
  /// Photo extractor failures (ExtractorException, DioErrorTranslator).
  static String needsLogin(String site) => 'This post needs you to be logged in. Import $site cookies in Settings.';
  static const notFound = 'This post isn’t available. It may have been removed or made private.';
  static const noMedia = 'Couldn’t find any photos or videos in this post.';
  static const broken = 'The site changed and this post can’t be read right now. Try again after an app update.';
  static const rateLimited = 'The site is limiting requests. Try again in a few minutes.';
  static const downloadFailed = 'Downloading the photos failed. Try again.';
}

abstract final class LibraryMessages {
  /// Library screen header.
  static const title = 'Library';
  static const subtitle = 'Everything you download or convert, in one place.';

  /// Filter chips.
  static const all = 'All';
  static const videos = 'Videos';
  static const audio = 'Audio';
  static const photos = 'Photos';
  static const documents = 'PDFs';

  /// Empty state.
  static const emptyTitle = 'Nothing here yet';
  static const emptyBody = 'Downloads and conversions land here. Save them to Photos or Files whenever you like.';
  static const goToDownload = 'Go to Download';

  /// Empty result of a search or filter.
  static const noMatchesTitle = 'No matches';
  static const noMatchesBody = 'Try another search or filter.';

  /// Error state when the Library can't be read.
  static const loadFailed = "Your Library couldn't be read. Restart the app to try again.";

  /// Search field, sort menu and storage summary. {count} items, {size} formatted bytes.
  static const searchHint = 'Search by title or uploader';
  static const sort = 'Sort';
  static const sortNewest = 'Newest';
  static const sortOldest = 'Oldest';
  static const sortLargest = 'Largest';
  static String summary(int count, String size) => '$count ${count == 1 ? 'item' : 'items'} · $size';

  /// Selection mode. {count} selected items.
  static const select = 'Select';
  static const done = 'Done';
  static String selected(int count) => '$count selected';

  /// Item actions (action sheet and viewer).
  static const saveToPhotos = 'Save to Photos';
  static const saveToFiles = 'Save to Files';
  static const saveToFolder = 'Save to folder';
  static const info = 'Info';
  static const play = 'Play';
  static const pause = 'Pause';
  static const mute = 'Mute';
  static const unmute = 'Unmute';

  /// Toasts after an action.
  static const savedToPhotos = 'Saved to Photos';
  static const savedToFiles = 'Saved to Files';

  /// {count} files copied into the chosen folder.
  static String savedToFolder(int count) => count == 1 ? 'Saved to the folder' : 'Saved $count files to the folder';
  static const deleted = 'Deleted from the app';
  static const audioNotForPhotos = "Audio can't go to Photos. Use Save to Files instead.";

  /// Save failures (GalleryErrorTranslator).
  static const photosAccessDenied = 'Allow access to Photos in Settings to save there.';
  static const photosUnsupportedFormat = "Photos can't open this file type. Use Save to Files instead.";
  static const saveToPhotosFailed = "Couldn't save to Photos.";

  /// Delete dialog. {count} items.
  static String deleteTitle(int count) => count == 1 ? 'Delete from app?' : 'Delete $count items from app?';
  static const deleteBody = 'The file will be deleted from the app. Copies you saved to Photos or Files stay.';

  /// Info sheet rows.
  static const infoSource = 'Source';
  static const infoSize = 'Size';
  static const infoFormat = 'Format';
  static const infoDuration = 'Duration';
  static const infoAdded = 'Added';
  static const infoFile = 'File';

  /// Grouped post card: semantic label. {count} items.
  static String groupCount(int count) => '$count items';

  /// Viewer: the item was deleted or can't be played.
  static const cantPlay = "This file can't be played here.";
  static const cantOpenPdf = "This PDF can't be shown here.";

  /// Post page (a grouped post or a tool's several outputs). {count} items.
  static const postItems = 'Items';
  static const saveAllToPhotos = 'Save all to Photos';
  static const saveAllToFolder = 'Save all to folder';
  static const shareAll = 'Share all';
  static const deleteAll = 'Delete all';
}

abstract final class ConvertMessages {
  /// Convert screen header.
  static const title = 'Convert';
  static const subtitle = "Change a file's format, or make it smaller.";

  /// Toast when a conversion finishes.
  static const addedToLibrary = 'Converted and added to your Library';

  /// Source section and tiles.
  static const pickFile = 'Pick a file';
  static const fromLibrary = 'From Library';
  static const fromLibraryBody = 'Anything you downloaded';
  static const fromPhotos = 'From Photos';
  static const fromPhotosBody = 'Videos and photos on this device';
  static const fromPhotosPagesBody = 'Photos on this device';
  static const fromFiles = 'From Files';
  static const fromFilesBody = 'Any video, audio or image file';

  /// "What you can do" section.
  static const whatYouCanDo = 'What you can do';
  static const videoFormats = 'Video';
  static const audioFormats = 'Audio';
  static const imageFormats = 'Images';
  static const shrink = 'Make smaller';
  static const shrinkBody =
      'Lower the resolution or quality of videos and photos, and see the size before you keep it.';

  /// Library picker sheet.
  static const pickFromLibrary = 'Pick from Library';
  static const libraryEmpty = 'Nothing in the Library yet. Download something first.';

  /// Picked file card. {duration} formatted, {size} formatted bytes.
  static const reading = 'Reading the file…';
  static const original = 'Original';

  /// Step 2: mode and options.
  static const whatToDo = 'What to do';
  static const convertMode = 'Convert';
  static const compressMode = 'Compress';
  static const convertTo = 'Convert to';
  static const noTargets = "There's nothing this file can be converted to on this device.";
  static const iphoneCompatible = 'iPhone-compatible';
  static const iphoneCompatibleBody = 'H.264 / HEVC with AAC audio, so it plays in the Photos app.';
  static const preset = 'Quality';
  static const presetHigh = 'High';
  static const presetMedium = 'Medium';
  static const presetSmall = 'Small';
  static const maxResolution = 'Max resolution';
  static String resolution(int height) => '${height}p';
  static const aimForSize = 'Aim for a size';
  static String aboutMb(int mb) => 'About $mb MB';
  static const targetTooLow = 'That size is very small for this video. Pick a lower resolution for a sharper result.';
  static const imageSize = 'Size';
  static String pixels(int side) => '$side px';
  static String percent(int percent) => '$percent%';
  static const imageQuality = 'Quality';
  static const stripMetadata = 'Remove location and camera info';
  static const stripMetadataBody = 'Strips EXIF metadata such as GPS.';
  static String outputFormat(String format) => 'Saves as $format';

  /// The start button, with the size estimate when there is one.
  static String convertButton(String? size) => size == null ? 'Convert' : 'Convert · about $size';
  static String compressButton(String? size) => size == null ? 'Compress' : 'Compress · about $size';

  /// Running job.
  static const converting = 'Converting';
  static const compressing = 'Compressing';
  static const waitingForSlot = 'Waiting for another conversion to finish…';
  static const cancelConvert = 'Cancel conversion';

  /// Step 3: result. {before} / {after} formatted sizes, {percent} 0–100.
  static const resultBody = 'Saved in your Library. The original is untouched.';
  static const before = 'Before';
  static const after = 'After';
  static String smaller(int percent) => '−$percent%';
  static String larger(int percent) => '+$percent%';
  static const done = 'Done';
  static const tryAgain = 'Try again';

  /// Short Save to Photos / Save to Files labels for the result's pinned
  /// button row on phones.
  static const savePhotosShort = 'Photos';
  static const saveFilesShort = 'Files';

  /// Failures.
  static const unreadable = "This file can't be read. Pick a video, audio or image file.";
  static const failed = 'The conversion failed. Try another format or setting.';
  static String imageFailed(String format) => "This image couldn't be saved as $format on this device.";
  static const cancelled = 'Conversion cancelled.';
}

abstract final class ToolsMessages {
  /// Tools hub header.
  static const title = 'Tools';
  static const subtitle = 'Convert, edit videos, images and PDFs, and make GIFs, all on this device.';

  /// Hub cards: a name and a few words.
  static const convertTitle = 'Convert & compress';
  static const convertCard = 'Change formats or make files smaller';
  static const editVideoCard = 'Trim, merge, reframe or add sound';
  static const gifMakerCard = 'From videos or images, or GIF to MP4';
  static const editPdfCard = 'Merge, split, arrange or unlock';
  static const editImageCard = 'Turn, flip, crop or resize';

  /// The GIF maker and its three modes.
  static const gifMaker = 'GIF maker';
  static const gifFromVideo = 'From video';
  static const gifFromImages = 'From images';
  static const gifToMp4 = 'GIF to MP4';

  /// Tool screen headers.
  static const editPdf = 'PDF editor';
  static const editPdfBody =
      'Merge, split, reorder, shrink or unlock PDFs, make them from images, or save pages as images.';
  static const videoToGif = 'Video to GIF';
  static const videoToGifBody = 'Turn a part of a video into an animated GIF.';
  static const imagesToGif = 'Images to GIF';
  static const imagesToGifBody = 'Make an animated GIF from photos.';
  static const gifToVideo = 'GIF to MP4';
  static const gifToVideoBody = 'Turn a GIF into a video that plays everywhere.';
  static const editVideo = 'Video editor';
  static const editVideoBody = 'Trim, split, merge and reframe videos, remove their sound or add your own.';
  static const editImage = 'Image editor';
  static const editImageBody = 'Turn, flip, crop or resize an image, or change its format.';

  /// Source section.
  static const pickFile = 'Pick a file';
  static const pickFiles = 'Pick files';
  static const fromLibrary = 'From Library';
  static const fromLibraryBody = 'Files already in your Library';
  static const fromPhotos = 'From Photos';
  static const fromPhotosBody = 'Photos and videos on this device';
  static const fromPhotosPagesBody = 'Photos on this device';
  static const fromFiles = 'From Files';
  static const filesPagesBody = 'PDF, JPG, PNG, WebP or HEIC files';
  static const filesImagesBody = 'JPG, PNG, WebP or HEIC files';
  static const filesVideoBody = 'MP4, MOV, MKV or WebM files';
  static const filesGifBody = 'GIF files on this device';
  static const filesAudioBody = 'MP3, M4A, WAV, FLAC or OGG files';
  static const reading = 'Reading…';
  static const addMore = 'Add more';
  static const clearAll = 'Clear';
  static const moveUp = 'Move up';
  static const moveDown = 'Move down';
  static String pageCount(int count) => count == 1 ? '1 page' : '$count pages';
  static const locked = 'Password protected';
  static String fileCount(int count) => count == 1 ? '1 file' : '$count files';

  /// Library picker sheet. {count} picked items.
  static const libraryNothingFits = 'Nothing in your Library fits this tool yet.';
  static String addPicked(int count) => count == 0 ? 'Add' : 'Add $count';

  /// Picked files of the wrong type.
  static const wrongTypeImages = "That isn't an image. Pick JPG, PNG, WebP or HEIC files.";
  static const wrongTypePages = "That isn't a PDF or an image.";
  static const wrongTypeVideo = "That isn't a video. Pick an MP4, MOV, MKV or WebM file.";
  static const wrongTypeGif = "That isn't a GIF.";
  static const wrongTypeAudio = "That isn't an audio file. Pick an MP3, M4A, WAV, FLAC or OGG file.";

  /// Failures. {title} the file's name.
  static const unreadablePdf = "This PDF can't be opened. It may be damaged.";
  static const wrongPassword = 'That password is wrong.';
  static const pdfFailed = "The PDF couldn't be made. Try again with other files.";
  static const lockedPdf = 'This PDF is password protected. Enter its password first.';
  static const noPages = 'There are no pages left to save.';
  static const failed = "The tool couldn't finish. Try other settings.";
  static String imageUnreadable(String title) => "“$title” couldn't be read.";

  /// Library titles of results. {title} the first input's title.
  static String imagesTitle(String title) => '$title and more';

  /// PDF editor: pictures that become pages.
  static const pageFit = 'Fit image';
  static const pageA4 = 'A4';
  static const pageLetter = 'Letter';
  static const orientation = 'Orientation';
  static const orientationAuto = 'Auto';
  static const orientationPortrait = 'Portrait';
  static const orientationLandscape = 'Landscape';
  static const margin = 'Margin';
  static const marginNone = 'None';
  static const marginSmall = 'Small';
  static const marginLarge = 'Large';
  static const orientationFitNote = 'Fit image makes each page the size of its image.';

  /// PDF editor: saving images. {dpi} dots per inch.
  static const imageFormat = 'Format';
  static const quality = 'Quality';
  static const dpiScreen = 'Screen';
  static const dpiStandard = 'Standard';
  static const dpiPrint = 'Print';
  static String dpi(int dpi) => '$dpi dpi';

  /// Split options. {count} pages or parts.
  static const splitHow = 'How to split';
  static const splitEach = 'Every page';
  static const splitEvery = 'Every few pages';
  static const splitRanges = 'Ranges';
  static const pagesPerPart = 'Pages per part';
  static const rangesHint = 'e.g. 1-3, 5, 8-10';
  static const rangesInvalid = 'Use page numbers and ranges like 1-3, 5.';
  static String splitParts(int count) => count == 1 ? 'Makes 1 PDF' : 'Makes $count PDFs';

  /// PDF editor: pages and tools. {number} 1-based page number, {count} pages.
  static const pagesHint = 'Tap pages to select them. Press and hold one to drag it somewhere else.';
  static String page(int number) => 'Page $number';
  static String pagesSelected(int count) => count == 1 ? '1 page selected' : '$count pages selected';
  static const pickPages = 'Pick PDFs or images';
  static const addPages = 'Add pages';
  static const selectAll = 'Select all';
  static const selectNone = 'Select none';

  /// PDF editor: the save sheet. {count} images.
  static const saveFile = 'Save file';
  static const onePdf = 'One PDF';
  static const severalPdfs = 'Several PDFs';
  static const asImages = 'Images';
  static const savePdfs = 'Save PDFs';
  static const imagePages = 'Pages made from images';
  static String makesImages(int count) => count == 1 ? 'Makes 1 image' : 'Makes $count images';

  /// PDF editor: smaller PDFs.
  static const compression = 'Compression';
  static const compressNone = 'None';
  static const compressLight = 'Light';
  static const compressMedium = 'Medium';
  static const compressStrong = 'Strong';
  static const compressNote =
      "Pages become images, so text can't be selected or searched afterwards. Best for scans and photo PDFs; "
      'a PDF that would get bigger is left as it is.';

  /// PDF editor: a locked PDF.
  static const passwordHint = "The PDF's password";

  /// GIF and trim options. {seconds} formatted times.
  static const part = 'Part of the video';
  static String range(String start, String end, String length) => '$start – $end · $length';
  static const frameRate = 'Frames per second';
  static String fps(int fps) => '$fps fps';
  static const width = 'Width';
  static String pixels(int pixels) => '$pixels px';
  static const perImage = 'Each image shows for';
  static String seconds(String seconds) => '$seconds s';
  static const longGif = 'Long GIFs get big quickly. Keep it under 10 seconds.';
  static const noLength = 'Pick a part longer than a fraction of a second.';

  static const startHere = 'Start here';
  static const endHere = 'End here';
  static const partHint = 'Play or scrub the video, then set the part with Start here and End here.';
  static const noPreview = "This video can't be previewed here. Set the part with the slider and times.";

  /// Video editor: picking, lanes and tools. {lane} a lane's name.
  static const pickVideos = 'Pick videos';
  static const videoLane = 'Video';
  static const videoSoundLane = 'Video sound';
  static const audio1Lane = 'Audio 1';
  static const audio2Lane = 'Audio 2';
  static const addVideo = 'Add video';
  static const addAudio = 'Add audio';
  static String addAudioTo(String lane) => 'Add audio to $lane';
  static String muteLane(String lane) => 'Turn off $lane';
  static String unmuteLane(String lane) => 'Turn on $lane';
  static const splitClip = 'Split';
  static const moveLeft = 'Move left';
  static const moveRight = 'Move right';
  static const removeSound = 'Mute';
  static const restoreSound = 'Unmute';
  /// Short, to fit a tool button: left to right, and top to bottom.
  static const mirrorClip = 'Mirror';
  static const flipClip = 'Flip';
  static const undo = 'Undo';
  static const redo = 'Redo';
  static const zoomIn = 'Zoom in';
  static const zoomOut = 'Zoom out';
  static const playheadLabel = 'Position';
  static const volume = 'Volume';
  static const zoom = 'Zoom';
  static const noSound = 'This clip has no sound.';
  static const laneOff = 'The sound of this track is turned off.';
  static const selectHint = 'Tap a clip to trim, move, rotate, flip, zoom or change its volume.';
  static const noEditorPreview = "This clip can't be played here, but you can still edit and save it.";

  /// Both editors: leave and drop the edit.
  static const exitEditor = 'Exit';
  static const exitEditorTitle = 'Exit without saving?';
  static const exitEditorBody = 'Your changes here are dropped. Your files stay as they are.';
  static const keepEditing = 'Keep editing';

  /// Video editor: the frame. Shapes name where they're used.
  static const frame = 'Frame';
  static const shape = 'Shape';
  static const shapeOriginal = 'Original';
  static const shapeWide = '16:9 · YouTube, landscape';
  static const shapeCinema = '21:9 · Cinema';
  static const shapeVertical = '9:16 · Reels, TikTok, Shorts';
  static const shapePortrait = '4:5 · Instagram, Facebook feed';
  static const shapeSquare = '1:1 · Square';
  static const pictureFit = 'Picture';
  static const fillFrame = 'Fill';
  static const fitFrame = 'Fit';
  static const fillFrameNote = 'Fills the frame and cuts off what sticks out. Drag the video to choose what shows.';
  static const fitFrameNote = "Shows the whole picture, with black bars where it doesn't fit.";
  static const zoomNote = 'To zoom, pinch the video or tap a clip and use Zoom. Then drag the video to move it.';

  /// Video editor: how one clip goes into the next. {seconds} formatted.
  static const transition = 'Transition';
  static const transitionNone = 'None';
  static const transitionCrossfade = 'Crossfade';
  static const transitionFadeBlack = 'Fade through black';
  static const transitionSlide = 'Slide';
  static const transitionWipe = 'Wipe';
  static const transitionSwipeUp = 'Swipe up';
  static const transitionWhip = 'Whip pan';
  static const transitionZoom = 'Zoom in';
  static const transitionFlash = 'Flash';
  static const transitionGlitch = 'Glitch';
  static const transitionBlur = 'Blur';
  static const transitionCircle = 'Circle';
  static const transitionClock = 'Clock';
  static const transitionDoors = 'Doors';
  static const transitionSlideBack = 'Slide back';
  static const transitionSoftWipe = 'Soft wipe';
  static const transitionSwipeDown = 'Swipe down';
  static const transitionWhipUp = 'Whip up';
  static const transitionShutter = 'Shutter';
  static const transitionIris = 'Iris';
  static const transitionBox = 'Box';
  static const transitionSqueeze = 'Squeeze';
  static const transitionBlinds = 'Blinds';
  static const transitionGrey = 'Black and white';
  static const transitionLength = 'Length';
  static const transitionEverywhere = 'Use between all clips';
  static const transitionNote =
      'Both clips show during a transition, so the video gets shorter by its length. Added sound stays where it is.';
  static String transitionShortened(String seconds) =>
      'These clips are short, so this transition takes $seconds s.';

  /// Video editor: a clip's colours.
  static const filter = 'Filter';
  static String filterAmount(VideoFilter filter) => filter == .none ? filterName(filter) : '${filterName(filter)} strength';
  static const filterEverywhere = 'Use on all clips';
  static String filterName(VideoFilter filter) => switch (filter) {
    .none => 'No filter',
    .vivid => 'Vivid',
    .bright => 'Bright',
    .warm => 'Warm',
    .cool => 'Cool',
    .golden => 'Golden hour',
    .yellow => 'Yellow',
    .green => 'Green',
    .teal => 'Teal',
    .blue => 'Blue',
    .purple => 'Purple',
    .pink => 'Pink',
    .red => 'Red',
    .cinema => 'Cinema',
    .moody => 'Moody',
    .neon => 'Neon',
    .faded => 'Faded',
    .vintage => 'Vintage',
    .sepia => 'Sepia',
    .mono => 'Black & white',
    .noir => 'Noir',
    .negative => 'Negative',
  };

  /// Video editor: texts on the video.
  static const textLane = 'Text';
  static const addText = 'Add text';
  static const editText = 'Edit text';
  static const textHint = 'Type your text';
  static const textTitle = 'Title';
  static const textTitleBody = 'Big text in the middle';
  static const textSubtitle = 'Subtitle';
  static const textSubtitleBody = 'A line at the bottom, on a dark box';
  static const textCaption = 'Caption';
  static const textCaptionBody = 'Bold words that come in one by one';
  static const textWatermark = 'Watermark';
  static const textWatermarkBody = 'Your name in a corner, for the whole video';
  static String textSample(TextKind kind) => switch (kind) {
    .title => 'Your title',
    .subtitle => 'Your subtitle',
    .caption => 'Your caption here',
    .watermark => '@yourname',
  };
  static const textStyle = 'Style';
  static const textShadow = 'Shadow';
  static const textOutline = 'Outline';
  static const textBox = 'Dark box';
  static const textLabel = 'Colour label';
  static const textNeon = 'Neon';
  static const textFaint = 'See-through';
  static const textFont = 'Font';
  static const textFontBold = 'Bold';
  static const textFontClean = 'Clean';
  static const textFontSerif = 'Serif';
  static const textFontTypewriter = 'Typewriter';
  static const textColour = 'Colour';
  static String textTint(TextTint tint) => switch (tint) {
    .white => 'White',
    .black => 'Black',
    .yellow => 'Yellow',
    .orange => 'Orange',
    .red => 'Red',
    .pink => 'Pink',
    .purple => 'Purple',
    .blue => 'Blue',
    .cyan => 'Cyan',
    .green => 'Green',
  };
  static const textMotion = 'Animation';
  static const textMotionNone = 'None';
  static const textMotionFade = 'Fade';
  static const textMotionSlideUp = 'Slide up';
  static const textMotionPop = 'Pop';
  static const textMotionTypewriter = 'Typing';
  static const textMotionWords = 'Word by word';
  static const textPlace = 'Position';
  static const textTop = 'Top';
  static const textMiddle = 'Middle';
  static const textBottom = 'Bottom';
  static const textTopLeft = 'Top left';
  static const textTopRight = 'Top right';
  static const textBottomLeft = 'Bottom left';
  static const textBottomRight = 'Bottom right';
  static const textPlaceNote = 'You can also drag the text on the video, and pinch it to resize.';
  static const textWholeVideo = 'Show for the whole video';

  /// Video editor: the save sheet. {length} formatted.
  static const save = 'Save';
  static const saveVideo = 'Save video';
  static const nothingEdited = 'Nothing has changed yet. Trim, split or add something first.';
  static String resultLength(String length) => 'The new video will be $length long.';
  static const output = 'Save as';
  static const oneVideo = 'One video';
  static const separateVideos = 'Separate videos';
  static const exactCut = 'Frame-exact cut';
  static const exactCutBody = 'Re-encodes the video: slower, but cuts exactly where you set.';
  static const reencodeNote = 'The video is re-encoded, so it takes about as long as converting it.';
  static const fitNote = "The videos take the first one's shape, with black bars where they don't fit.";
  static const soundCutNote = 'Sound that goes on after the video ends is cut off.';

  /// Image editor: size. {width} × {height} pixels, {percent} 25–400.
  static const size = 'Size';
  static String percent(int percent) => '$percent%';
  static String dimensions(int width, int height) => '$width × $height px';
  static const upscaleNote = "Bigger images are smoothed and sharpened; they can't gain real detail.";

  /// Image editor: turn and crop.
  static const rotate = 'Rotate';
  static const rotateLeft = 'Rotate left';
  static const rotateRight = 'Rotate right';
  static const flipHorizontal = 'Flip horizontally';
  static const flipVertical = 'Flip vertically';
  static const crop = 'Crop';
  static const cropOriginal = 'Original';
  static const cropSquare = '1:1';
  static const cropPortrait = '4:5';
  static const cropStory = '9:16';
  static const cropWide = '16:9';
  static const cropPhoto = '3:2';
  static const cropNote = 'The crop is centred.';
  static const noChanges = 'Change something about the image first.';

  /// Start buttons.
  static const saveImages = 'Save images';
  static const savePdf = 'Save PDF';
  static const unlock = 'Unlock';
  static const makeGif = 'Make GIF';
  static const makeVideo = 'Make MP4';
  static const saveImage = 'Save image';

  /// Running job.
  static const working = 'Working';
  static const waiting = 'Waiting for another conversion to finish…';
  static const cancelJob = 'Cancel';
  static const cancelled = 'Cancelled.';
  static const tryAgain = 'Try again';

  /// Result. {count} files made.
  static String resultTitle(int count) => count == 1 ? 'Added to your Library' : '$count files added to your Library';
  static const resultBody = 'The originals are untouched.';
  static String sizeChange(String before, String after) => '$before → $after';
  static const addedToLibrary = 'Done and added to your Library';
  static const open = 'Open';
  static const done = 'Done';
}

abstract final class SettingsMessages {
  /// Settings screen header.
  static const title = 'Settings';
  static const subtitle = 'Defaults, cookies, storage and the download engine.';

  /// Appearance section.
  static const appearance = 'Appearance';
  static const theme = 'Theme';
  static const themeSystem = 'System';
  static const themeDark = 'Dark';
  static const themeLight = 'Light';

  /// Downloads section.
  static const downloads = 'Downloads';
  static const defaultVideoQuality = 'Default video quality';
  static const defaultAudioQuality = 'Default audio quality';
  static const best = 'Best';
  static String resolution(int value) => value == 2160 ? '4K' : '${value}p';
  static String kbps(int value) => '$value kbps';
  static const iphoneCompatible = 'iPhone-compatible video';
  static const iphoneCompatibleBody = 'H.264 / HEVC in MP4, so videos play in the iPhone Photos app';
  static const photosToJpg = 'Convert photos to JPG';
  static const photosToJpgBody = 'Off keeps the original WebP or HEIC';

  /// This device section: opens the System page.
  static const device = 'This device';
  static const systemBody = 'RAM, CPU, GPU, network, battery and speed tests';

  /// Library & storage section.
  static const libraryStorage = 'Library & storage';
  static const askRemove = 'Ask to remove after saving';
  static const askRemoveBody = 'After Save to Photos or Files, offer to delete the app’s copy';
  static const storageUsed = 'Storage used';
  static const storageVideos = 'Videos';
  static const storageAudio = 'Audio';
  static const storagePhotos = 'Photos';
  static const storageDocuments = 'PDFs';
  static const storageEmpty = '0 KB';
  static const clearSaved = 'Clear saved items';
  static String clearSavedBody(int count, String size) =>
      count == 0 ? 'Nothing saved to Photos or Files yet' : '$count saved to Photos or Files · $size';
  static String clearSavedTitle(int count) => count == 1 ? 'Delete 1 saved item?' : 'Delete $count saved items?';
  static const clearSavedConfirmBody =
      'They’re deleted from the app only. The copies in Photos or Files stay where you saved them.';
  static const clear = 'Clear';
  static String cleared(int count) => count == 1 ? 'Deleted 1 item' : 'Deleted $count items';

  /// Cookies section.
  static const cookies = 'Cookies';
  static const cookiesTile = 'Logged-in content';
  static String cookiesBody(int count) => count == 0
      ? 'Import cookies for private posts and Stories'
      : count == 1
      ? 'Cookies imported for 1 site'
      : 'Cookies imported for $count sites';

  /// Engine section.
  static const engine = 'Download engine';
  static const engineVersion = 'yt-dlp';
  static String engineBody(String? version) => version == null ? 'Starting…' : 'Version $version';
  static const engineUnavailable = 'Not available on this device yet';
  static const update = 'Update';
  static const updating = 'Updating…';
  static const checkOnLaunch = 'Check for updates on launch';
  static const checkOnLaunchBody = 'At most once a day. Updates only when you tap Update.';
  static String updateAvailable(String version) => 'Version $version is available. Update when a site stops working.';

  /// About section.
  static const about = 'About';
  static const aboutTile = 'About this app';
  static const aboutBody = 'Versions, licences, error log';
  static const rightsNotice = 'Your responsibility';
  static const rightsNoticeBody = 'What you can download';

  /// Developer section, debug builds only.
  static const developer = 'Developer';
  static const designGallery = 'Design gallery';
  static const designGalleryBody = 'Every base component, in both themes';

  /// Toast: a setting couldn't be saved.
  static const saveFailed = "Couldn't save the setting. Please try again.";
}

abstract final class CookiesMessages {
  /// Cookies screen header.
  static const title = 'Cookies';
  static const subtitle =
      'Some posts need you to be logged in. Import that site’s cookies so the app can download them as you.';

  /// Per-site rows.
  static const sites = 'Sites';
  static const notSet = 'No cookies';
  static String imported(int count, String date) => '${count == 1 ? '1 cookie' : '$count cookies'} · $date';
  static const import = 'Import';
  static const replace = 'Replace';
  static String removeTitle(String site) => 'Remove $site cookies?';
  static const removeBody = 'The app won’t be logged in to this site any more. Your browser stays logged in.';

  /// Toasts.
  static String importedToast(String site) => '$site cookies imported';
  static String removedToast(String site) => '$site cookies removed';

  /// Import failures.
  static const notCookiesFile = 'That isn’t a cookies.txt file. Export it in the Netscape format and try again.';
  static String noCookiesFor(String site) => 'That file has no $site cookies. Log in to $site, then export again.';

  /// Browser cookies (desktops).
  /// 11: browserBody no longer names macOS.
  static const browser = 'Use cookies from a browser';
  static const browserBody = 'Used for sites without a cookies.txt. Your computer may ask for permission.';
  static const browserNone = 'Off';
  static const browserSafari = 'Safari';
  static const browserChrome = 'Chrome';
  static const browserFirefox = 'Firefox';

  /// How-to section.
  static const howTo = 'How to get cookies.txt';
  static const step1 = 'On a computer, install a “Get cookies.txt” extension for your browser.';
  static const step2 = 'Log in to the site in that browser.';
  static const step3 = 'Open the site, click the extension and export cookies for the current site.';
  static const step4 = 'Copy the file to this device, then tap Import next to the site.';

  /// Privacy note.
  static const privacy =
      'Cookies stay on this device, in the app’s private folder. They are only sent to their own site and are never '
      'logged, uploaded or backed up. Remove them any time.';
}

abstract final class AboutMessages {
  /// About screen header.
  static const title = 'About';
  static const subtitle = 'Media Tool, for personal use.';

  /// Version rows.
  static const versions = 'Versions';
  static const appVersion = 'App';
  static const ytDlpVersion = 'yt-dlp';
  static const unknown = '—';

  /// Rows.
  static const more = 'More';
  static const licences = 'Open-source licences';
  static const licencesBody = 'The packages this app is built on';
  static const errorLog = 'Error log';
  static const errorLogBody = 'Copy it to paste into a bug report. It stays on this device.';
  static const copy = 'Copy';
  static String copied(int count) => count == 1 ? 'Copied 1 entry' : 'Copied $count entries';
  static const errorLogEmpty = 'The error log is empty.';
  static const appName = 'Media Tool';
}

/// System monitor: the live strip on the Download page and the System page.
abstract final class SystemMessages {
  /// System page header.
  static const title = 'System';
  static const subtitle = 'Live stats for this device, updated every second. They never leave it.';

  /// Metric names.
  static const memory = 'RAM';
  static const cpu = 'CPU';
  static const gpu = 'GPU';
  static const network = 'Network';
  static const storage = 'Storage';
  static const battery = 'Battery';

  /// Tools and Convert: the CPU / GPU / RAM row.
  static const usageNote = 'How busy this device is right now, all apps together';

  /// What each metric covers (System page cards).
  static const memoryBody = 'Memory in use by all apps and the system';
  static const cpuBody = 'Load across all cores';
  static const gpuBody = 'Load of the busiest graphics chip';
  static const networkBody = 'All traffic on this device, every app';
  static const storageBody = 'Space on the drive that holds the app';
  static const batteryBody = 'Charge level and power';

  /// CPU / GPU cards on systems that keep the live load private (CPU on Android, GPU on iOS).
  static const cpuInfoBody = 'Chip and cores. This system keeps CPU load private.';
  static const gpuInfoBody = 'Graphics chip. This system keeps GPU load private.';

  /// Storage card rows.
  static const storageUsed = 'Used';
  static const storageFree = 'Free';
  static const storageTotal = 'Total';
  static const appFiles = 'Media Tool files';

  /// The app's files: size and share of the drive, e.g. "1.2 GB · 0.5%".
  static String appShare(String size, String percent) => '$size · $percent';

  /// A share too small to round to 1%.
  static const underOnePercent = '<1%';

  /// Battery card rows.
  static const batteryStatus = 'Status';
  static const batteryCharging = 'Charging';
  static const batteryFull = 'Fully charged';
  static const batteryDischarging = 'On battery';
  static const batteryNotCharging = 'Plugged in, not charging';
  static const batteryTemperature = 'Temperature';
  static const batteryHealth = 'Health';
  static const batteryTimeLeft = 'Time left';
  static const batteryTimeToFull = 'Until full';
  static const batteryCycles = 'Cycles';

  /// Battery capacity rows.
  static const batteryDesignCapacity = 'Design capacity';
  static const batteryFullCapacity = 'Full charge';
  static const batteryRemaining = 'Charge left';
  static String mah(String amount) => '$amount mAh';

  /// CPU card rows.
  static const cpuProcessor = 'Processor';
  static const cpuCores = 'Cores';
  static const cpuThreads = 'Threads';
  static const cpuLayout = 'Layout';
  static const cpuMaxClock = 'Max clock';
  static String ghz(String value) => '$value GHz';

  /// Core clusters, fastest first: "8 performance + 4 efficiency",
  /// "1 prime + 3 performance + 4 efficiency".
  static String coreLayout(List<int> clusters) => switch (clusters) {
    [final performance, final efficiency] => '$performance performance + $efficiency efficiency',
    [final prime, final performance, final efficiency] =>
      '$prime prime + $performance performance + $efficiency efficiency',
    _ => clusters.join(' + '),
  };

  /// GPU card rows.
  static const gpuName = 'Graphics';
  static const gpuCores = 'GPU cores';

  /// RAM card rows.
  static const memoryType = 'Type';
  static const memoryManufacturer = 'Manufacturer';
  static const memoryClock = 'Clock';
  static String mhz(int value) => '$value MHz';

  /// Storage card drive rows.
  static const storageDrive = 'Drive';
  static const storageType = 'Type';
  static const storageNvmeSsd = 'NVMe SSD';
  static const storageSsd = 'SSD';
  static const storageHardDrive = 'Hard drive';

  /// Drive type and how it's attached, e.g. "NVMe SSD · Apple Fabric".
  static String storageTypeWithInterface(String type, String interface) => '$type · $interface';

  /// Speed tests (RAM and Storage cards).
  static const speedRead = 'Read speed';
  static const speedWrite = 'Write speed';
  static const speedCopy = 'Copy speed';
  static const testSpeed = 'Test speed';
  static const testSpeedAgain = 'Test again';
  static const testingSpeed = 'Testing…';
  static const memoryTestNote = 'Fills, reads and copies a large block of memory. Takes a few seconds.';
  static const storageTestNote = 'Writes a temporary file, reads it back and deletes it. Takes a few seconds.';

  /// Health condition with capacity left, e.g. "Good · 92%".
  static String batteryHealthWithPercent(String condition, String percent) => '$condition · $percent';

  /// Battery health (Android).
  static const healthGood = 'Good';
  static const healthOverheat = 'Overheating';
  static const healthDead = 'Dead';
  static const healthOverVoltage = 'Over voltage';
  static const healthFailure = 'Failing';
  static const healthCold = 'Too cold';

  static String celsius(double value) => '${value.toStringAsFixed(1)} °C';

  /// Battery time remaining: "45 min", "2 h 5 min".
  static String hoursMinutes(int minutes) => minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${minutes % 60} min';

  /// Network directions.
  static const download = 'Download';
  static const upload = 'Upload';

  /// Network speed when nothing is moving.
  static const idleSpeed = '0 KB/s';

  /// Shown for the first second, before there are two readings to compare.
  static const pending = '—';

  /// Sparkline caption.
  static const lastMinute = 'Last 60 seconds';

  /// Empty state when the device reports none of the stats.
  static const unavailableTitle = 'No stats on this device';
  static const unavailableBody = "This device doesn't share its memory, CPU or network use with apps.";

  static String percent(double value) => '${value.round()}%';
  static String memoryOf(String used, String total) => '$used of $total';
}

/// Sample content for the debug-only design gallery (Settings → Developer).
abstract final class DesignGalleryMessages {
  static const title = 'Design gallery';
  static const subtitle = 'Every base component. Switch the theme in Settings to see both.';
  static const buttons = 'Buttons';
  static const primary = 'Download';
  static const secondary = 'Save to Photos';
  static const tertiary = 'Select all';
  static const controls = 'Pickers and controls';
  static const video = 'Video';
  static const audio = 'Audio';
  static const photos = 'Photos';
  static const quality = 'Quality';
  static const progress = 'Progress';
  static const jobs = 'Job cards';
  static const finishJob = 'Finish the job';
  static const resetJob = 'Restart';
  static const sampleTitle = 'Sunset timelapse over the Himalayas, shot on a phone';
  static const sampleTitleShort = 'Street food tour';
  static const sampleStatus = '64% · 3.2 MB/s';
  static const sampleDetail = '1080p MP4 · 45 s left';
  static const sampleDone = '720p MP4 · 84 MB';
  static const sampleAudio = 'MP3 320 kbps · 9.4 MB';
  static const sampleDuration = '12:34';
  static const library = 'Library cards';
  static const photoGrid = 'Photo grid';
  static String selectedCount(int count) => 'Download $count photos';
  static const overlays = 'Sheets and dialogs';
  static const actionSheet = 'Action sheet';
  static const confirm = 'Confirm';
  static const savedPrompt = 'Saved prompt';
  static const deleteTitle = 'Delete this video?';
  static const deleteBody = 'It will be removed from the app. Copies saved to Photos or Files stay.';
  static const saveToFiles = 'Save to Files';
  static const states = 'States';
  static const sampleError = "The site didn't answer. Check your connection and try again.";

  /// Toasts section: one button per toast kind, plus long text, a stack and
  /// a repeat (skipped while the same toast is up).
  static const toasts = 'Toasts';
  static const toastsBody = 'Each button fires the real toast, the way a screen shows a message.';
  static const toastSuccess = 'Success';
  static const toastError = 'Error';
  static const toastWarning = 'Warning';
  static const toastInfo = 'Info';
  static const toastLong = 'Long text';
  static const toastStack = 'Stack of three';
  static const toastRepeat = 'Repeat';
  static const sampleSuccess = 'Saved to Photos.';
  static const sampleWarning = 'This site needs cookies to download. Import them in Settings.';
  static const sampleInfo = 'Engine is up to date.';
  static const sampleRepeat = 'Shown once, even when sent twice.';
  static const sampleLongToast =
      "Couldn't download this video. The site asked for a sign-in check, the cookies for it are out of date, "
      'and the engine could not find another way in. Import fresh cookies in Settings → Cookies, then try '
      'again. If it still fails, update the engine.';
}
