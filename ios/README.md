# NOVA PLAYER — Native iOS foundation

This folder starts the native iOS implementation. The existing PWA remains untouched.

## Storage model
- The user selects the existing music folder through the iOS document picker.
- The app stores a security-scoped bookmark and a lightweight in-app catalogue.
- Audio files are not imported into the app's Documents directory or copied into a media database.
- Playback opens the original file URL with AVPlayer.

## Current foundation
- Folder selection and bookmark restoration
- Recursive audio-file discovery, including files at the selected folder root
- Lightweight path/name/size catalogue
- Search by title and relative path
- AVPlayer playback and the iOS playback audio-session category
- Background audio capability declared in Info.plist

## Important iOS constraints
Folder-provider behavior and bookmark persistence must be validated on a physical iPhone. Some file providers may coordinate downloads or make files temporarily unavailable; this implementation does not promise that every provider supports permanent offline access. The first test target is the user's folder under **On My iPhone**.

## Next engineering steps
1. Add a complete Xcode project and signing configuration.
2. Test folder bookmark restoration after force-quit and device restart.
3. Validate playback of MP3/M4A/FLAC and provider-specific formats.
4. Add Now Playing metadata, lock-screen controls, remote commands and queue handling.
5. Add persistent playlists, favorites, ID3 metadata and a five-band EQ.
6. Run on-device tests for background playback, interruptions and file moves/deletions.

The PWA at the repository root is intentionally unchanged.