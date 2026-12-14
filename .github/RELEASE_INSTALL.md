## Download

**Android:** download `MediaTool-…-android.apk` (one file for every phone, tablet, emulator and Chromebook).
Open the file on your phone and allow "Install unknown apps" for your browser or Files app when asked.

**macOS:** download `MediaTool-…-macos.dmg`, open it and drag **Media Tool** into **Applications**.
The app isn't notarized by Apple, so the first launch is blocked. To open it:
1. Open the app once, and click **Done** when macOS warns you.
2. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to Media Tool.
(Or in Terminal: `xattr -dr com.apple.quarantine "/Applications/Media Tool.app"`.)

**Windows (64-bit):** download `MediaTool-…-windows-x64.zip`, extract it anywhere (for example your Documents folder) and run `Media Tool\media_tool.exe`.
The app isn't code-signed, so Windows may show "Windows protected your PC": click **More info → Run anyway**. Keep the extracted folder together (the app needs its `data` and `bin` folders).

**Linux (64-bit, GTK 3):** download `MediaTool-…-linux-x64.tar.gz`, then:
```
tar -xzf MediaTool-*-linux-x64.tar.gz
MediaTool/media_tool
```
Save to Files needs a file dialog (`xdg-desktop-portal`, `zenity` or `kdialog`). Videos can't be played inside the app on Linux.

**iPhone (iOS 15 or later):** download `MediaTool-…-ios-unsigned.ipa` and install it with [SideStore](https://sidestore.io) (or [AltStore](https://altstore.io)), which signs it with your own Apple ID.
1. Set up SideStore once by following its guide. The first setup needs a computer (Windows, macOS or Linux); after that everything happens on the iPhone.
2. Download the IPA on your iPhone (Safari saves it to Files), then in SideStore go to **My Apps → +** and choose the file.
3. With a free Apple ID the app lasts **7 days**. Refresh it in SideStore (**My Apps → Refresh All**) before it expires; SideStore can also refresh in the background.
4. To update, install the new IPA over the old one. Your Library, settings and cookies are kept. **Don't delete the app first**: deleting it deletes your downloads.

A free Apple ID allows 3 sideloaded apps at a time. The IPA is about 45 MB to download and the app about 110 MB once installed, because it includes Python and FFmpeg. iPhones can't run yt-dlp's JavaScript runtime, so a few YouTube qualities may be missing.

You're responsible for having the rights to anything you download.
