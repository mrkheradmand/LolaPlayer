<p align="center">
  <img src="Resources/LolaPlayerIcon.png" alt="Lola Player welcome screen" width="75">
 </p>
 
 <p align="center" style="font-size: 1.5em; font-weight: bold;">
  Lola Player
  </p>
  
 
<p align="center">
  ✨ <a href="#features">Features</a> | 🎞️ <a href="#supported-file-types">Supported file types</a> | ⌨️ <a href="#quick-controls">Quick controls</a> | ⬇️ <a href="https://github.com/mrkheradmand/LolaPlayer/releases/latest">Download</a> | 🕘 <a href="versions.md">Versions</a> | ⚖️ <a href="LICENSE">License</a>
</p>
  

<br />

A video and audio player for Mac. Save and name your favorite moments with bookmarks, find them across your files, and jump straight back to them. Keep the player on top while a video plays; it returns to normal when paused.

A Player with **named bookmarks at any video timestamp** and **Float on Top that follows playback**. 

> **Save a moment. Name it. Find it again.** Bookmark the selected time in any playable video and give the bookmark a meaningful name. Lola keeps bookmarks from all your videos in a separate, searchable **Bookmarks** list—even after you open another file or restart the app. Search by bookmark name or filename, then click a bookmark to reopen the video and start playback at the exact saved time.

**[Download Lola Player for Mac](https://github.com/mrkheradmand/LolaPlayer/releases/latest)** · Apple Silicon · macOS 27 or later

<p align="center">
  <img src="Resources/app.png" alt="Lola Player welcome screen" width="950">
</p>

Playback keeps your Mac awake and prevents the screen saver until you pause or finish.

Hide the last-played filename on the welcome screen in **Settings → General → Show last-played media name**. You can still resume with **Resume Last Media**.

In full screen, playback controls and the pointer hide after five seconds without mouse movement. Move the mouse over the player window to show them again; moving the mouse outside the player does not reveal them.

After saving a bookmark, click its confirmation within three seconds to open the frosted-glass naming bar. Type in **Name this bookmark** and press **Add** or Enter to save the name; Escape or an empty name keeps the saved bookmark.

Settings shows the app version and build beneath Lola Player in its sidebar.

The amplification button (`100%` / `+10%`…`+150%`) and Settings button sit beside the volume slider. Playback buttons turn green and show a pointing-hand cursor on hover, without a background highlight. Small yellow ticks on the seek bar mark the current file’s bookmarks and update when bookmarks change.

Left and right arrows move the text cursor while editing Library search or a bookmark name; playback seeking is disabled during text entry.

## Install

1. Download the latest **.dmg** from the link above.
2. Open it and drag **Lola Player** to **Applications**.
3. Eject the disk image and open Lola Player from Applications.

The app isn't notarized, so macOS may block the first launch. Go to **System Settings → Privacy & Security → Open Anyway**, or run this command in Terminal after moving the app to Applications:

```sh
xattr -dr com.apple.quarantine "/Applications/Lola Player.app"
```

Installation instructions are also included in **Install Notes.txt** inside the disk image. No extra playback software is needed.

<p align="center">
  <img src="Resources/app-bookmark.png" alt="Lola Player bookmark list" width="950">
</p>

The app uses a flat mint-green play icon on a charcoal tile, with transparent padding for a balanced size in the Dock.

## Features

To keep Lola in the Dock after closing its window, enable **Settings → General → Keep running when the player window closes**. Closing pauses playback; click the Dock icon to reopen, then press Play to resume. **⌘Q** quits the app. The setting is off by default.

Drag media files or folders onto **Library → Playlist** to add them without starting playback. Folders include media in all subfolders; existing playlist items are not duplicated. Drag a Playlist card over the upper or lower half of another card to choose the insertion line; drop below the last item to move it to the end. The order is remembered. Partially played files show their current-time value in green. Fully watched files return that time to gray and show a green “Watched” label after the bookmark count. Hover over the icon on the left of a Playlist filename to turn it into a checkmark and click to mark the file Watched; click it again to remove Watched and reset its timer to 00:00. Right-click a Playlist item for Play, Show in Finder, Relocate File…, and Remove from Playlist. Status is remembered between launches. Bookmark counts and watch status update in the open Playlist automatically. Opening Library or switching tabs scrolls the playing file near the top when it is in the visible results. Click the search icon beside + to show or hide the search area with a short fade. Its existing search field and sorting panel are unchanged. Click the sorting icon at the right of Search to reveal sorting options below it. Choose a sort button; click it again to reverse the direction shown by its arrow. **Name** is the first option in Playlist and Bookmarks and sorts filenames A–Z; click it again for Z–A. Playlist also offers an Only current folder switch.

The menu and player window open before your library and playback engine finish loading.

- Named, searchable bookmarks that stay saved when you close the app.
- Float on Top during playback, full screen, and adjustable window sizes. **View → Remember Window Position and Size** restores your window when you reopen the app.
- Media-only view (**2**) fits the window to the video and overlays the progress bar over the bottom of the player area. The bar hides after five seconds without mouse movement over the player and reappears only when the mouse moves over the player window (moving outside the player keeps it hidden). Press **1** to restore the full interface. Your choice is remembered when you reopen the app. Right-click the player and choose **Close** to close the window or **Quit** to exit Lola Player.
- Drag the player to move its window; click once to play/pause and twice for full screen.
- Hover or drag along the progress bar to see the time and a thumbnail for local video files. Cached previews appear immediately.
- A separate, resizable library window for playlists, history, and bookmarks. It opens beside the player when space allows and floats at the right-center in full screen.
- Playlists, playback history, shuffle, repeat, and A–B looping. With **Repeat Off**, playback stops at the end of the current file, even if Shuffle is on.
- Scroll up or down over the active video to raise or lower volume. A mouse wheel changes it in 5% steps; trackpad scrolling offers finer control.
- Amplify quiet video sound up to **250%** in **10%** steps from the player bar, **Audio** menu (**⌥↑ / ⌥↓**), or **Settings → Playback** seek bar, using dynamic compression and peak limiting to prevent clipping and protect laptop speakers.
- Playback speed from **0.25× to 4×**, frame stepping, and chapter navigation.
- Audio and subtitle selection, external subtitles, and timing adjustments.
- Mac media keys and Now Playing controls.
- Notifications when a new GitHub release is available.

## Supported file types

| Type | Formats |
| --- | --- |
| Video | MP4, MKV, MOV, AVI, WebM, M4V, WMV, FLV, MPEG/MPG, TS, 3GP/3G2, F4V, ASF, DIVX, M2TS/MTS/M2T, VOB/EVO, MXF, DV, Y4M, IVF, RM/RMVB, OGV/OGM, WTV, DAV, BIK/SMK, VVC/H266 |
| Audio | MP3, M4A, FLAC, WAV, OGG, Opus, AAC, MKA, OGA, WEBA, AIF/AIFF/AIFC, CAF, AU/SND, APE, WV, MPC, TTA, TAK, SHN, AMR, SPX, WMA, AC3/EAC3, DTS/DTSHD, THD/MLP, DSF/DFF, RA |
| MIDI | MID, MIDI (requires the Mac's built-in MIDI instrument) |
| Playlists | M3U, M3U8 |
| Subtitles | SRT, ASS, SSA, VTT, SUB (some SUB files need companion files) |
| Online media | Direct media links and compatible HTTP/HTTPS, RTSP, and RTMP streams |

Playback depends on the codecs used inside each file; not every variation has been tested. Live streams may not support seeking. Protected streaming services and video webpage links such as YouTube aren't supported.

Unencrypted Blu-ray folders and ISO images have limited support, without disc menus. DVD folders/images aren't supported by the current playback engine, but individual VOB files can play. Flash/SWF and tracker music files aren't supported.

## Quick controls

Open a file with **⌘O** or drag it onto the player. You can also open folders and playlists. Folders selected with **+** or **⌘O** include supported media in all subfolders.

The compact bottom controls show the timeline and playback buttons; the filename is in the title bar and Library.

Click and hold on the media, then move the mouse to drag the window. A click without dragging plays or pauses and briefly shows a matching icon in the center, which fades away over one second (shorter with Reduce Motion). Hovering over the progress bar previews a moment without seeking. Dragging the playhead also shows previews and seeks when released. A nearby cached image may appear first, marked with its approximate time, while the precise frame loads.

| Action | Shortcut |
| --- | --- |
| Show full interface | 1 |
| Media only with progress bar | 2 |
| Play / pause | Space |
| Bookmark the current moment | ⌘B |
| Add a bookmark with a name | ⌥B |
| Reset playback speed to 1× | ⌘\ |
| Browse all bookmarks | ⇧⌘B |
| Toggle Float on Top | ⌥⌘T |

⌥B works only with the player focused, outside text fields, Settings, and dialogs.

Space plays/pauses only when Lola’s player window is active; it stays available to Finder for Quick Look when Finder is active. Dedicated Mac media keys still work separately.

Press **1** or **2** while the player window is active and you aren’t typing in a text box. Click the video to return keyboard control from Library or About.

Use the **Bookmarks** tab to name, search, and replay saved moments. The **Playlist** and **History** tabs help you return to your media. All three tabs offer **Name** sorting in both directions. Click anywhere inside a tab button, including its padding, to switch lists. Open the library with **⌘L**, history with **⇧⌘H**, or bookmarks with **⇧⌘B**. The player keeps its current size.

Settings (**⌘,**) groups your preferences into **General**, **Playback**, and **Bookmarks**. Switches align along the right edge of each settings card. Changes apply immediately.

In **Settings → Bookmarks → Library data**, check the current data file size or choose **Remove Data**. Confirm to clear the playlist, history, bookmarks, and saved playback positions. Playback stops and your media files stay on disk.

## Updates

Lola checks for new releases when it opens and once a day while running. When configured with Sparkle delta updates, clicking **Install Update** downloads and applies only the small changed binary patch in-app and relaunches automatically (with the full `.dmg` still available on GitHub Releases for first-time installs).

To change automatic update behavior, use **Settings → General → Updates** (**Automatically check for updates**, **Check interval** for Daily/Weekly/Monthly, **Automatically download updates**, and **Check for updates on app open (in background)**) or **Automatically check for updates** in **Lola Player → About Lola Player**. Use **Lola Player → Check for Updates…** or **Check for Updates** in About to check manually at any time. Press **⌘A** outside text fields to open About (in text fields it still selects all). **About Lola Player** uses the same dark theme as Settings, with the app icon, update controls, and repository, release, and license links. It also shows **Latest Version** or **New version available!** with the version information. About closes when you return to the player or switch apps; open it again from the app menu.

## License

Lola Player’s original code and documentation are available under the [MIT License](LICENSE). <br>
Copyright © 2026 J Kheradmand. Bundled playback libraries retain their own licenses.

## Version

| App | Release |
| --- | --- |
| Version | 1.30.1, build 88 |


See [release notes](versions.md) for what's changed.<br>
See [Technical README](README-technical.md) for advanced users.
