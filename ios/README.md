# NOVA PLAYER — Native iOS

The native iOS implementation is being developed on `native/ios-foundation`. The PWA at the repository root is intentionally preserved and unchanged.

## Current implementation

- SwiftUI application shell and XcodeGen project definition
- Folder selection through the iOS document picker
- Security-scoped folder access with a persisted bookmark attempt
- Recursive audio-file discovery, including files directly in the selected folder root
- Lightweight catalogue containing file path, name, extension and size
- Search by title and relative path
- Direct AVPlayer playback from the original file URL (no import or media-file copy)
- Basic playback queue with next/previous and automatic advance
- iOS playback audio-session category and lock-screen / Control Center remote commands
- Background audio mode declaration
- GitHub Actions workflow for an unsigned iOS Simulator build

## Data and storage policy

The catalogue stores metadata only. Audio bytes are not copied into the app's Documents folder or an app-managed media library. The source folder remains the user's `On My iPhone/jetAudio` folder.

## Known validation limits

This source has not yet been compiled by Xcode or tested on a physical iPhone. The GitHub Actions build job was created, but its run is currently queued and no successful build result is available yet. Therefore, this is a development foundation, not an installable release.

The following must be tested on-device:
- Whether iOS restores the selected folder bookmark after force-quit and restart
- Whether the Files provider grants persistent access to the selected folder and all nested files
- Playback behavior when the app is backgrounded or the screen is locked
- File access after moving, renaming or deleting source files
- Actual codec support for the user's audio collection (especially FLAC and unusual encodings)

A Files provider can impose its own download, coordination or availability behavior. No app can guarantee permanent offline availability for every provider.

## Next implementation milestones

1. Obtain a successful Xcode Simulator build and fix all compiler errors.
2. Test folder access and long-running background playback on the actual iPhone.
3. Add ID3 metadata extraction and artwork.
4. Add persistent favorites, user playlists, queue persistence and playback restoration.
5. Implement a five-band audio EQ using an audio processing graph and validate CPU/battery behavior.
6. Add polished Now Playing UI, seek/progress, shuffle/repeat and interruption handling.
7. Prepare signed device build after Apple signing configuration is available.
