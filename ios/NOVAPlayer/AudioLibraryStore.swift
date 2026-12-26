import Foundation
import Combine

@MainActor
final class AudioLibraryStore: ObservableObject {
    @Published private(set) var tracks: [AudioTrack] = []
    @Published private(set) var favoriteTrackIDs: Set<String> = []
    @Published private(set) var isScanning = false
    @Published var errorMessage: String?
    let folderAccess = FolderAccessManager()

    private let supportedExtensions: Set<String> = ["mp3", "m4a", "aac", "wav", "aiff", "aif", "caf", "flac", "alac"]
    private let favoritesKey = "nova.player.favoriteTrackIDs"

    init() {
        if let saved = UserDefaults.standard.array(forKey: favoritesKey) as? [String] {
            favoriteTrackIDs = Set(saved)
        }
    }

    func isFavorite(_ track: AudioTrack) -> Bool {
        favoriteTrackIDs.contains(track.id)
    }

    func toggleFavorite(_ track: AudioTrack) {
        if favoriteTrackIDs.contains(track.id) {
            favoriteTrackIDs.remove(track.id)
        } else {
            favoriteTrackIDs.insert(track.id)
        }
        UserDefaults.standard.set(Array(favoriteTrackIDs), forKey: favoritesKey)
    }

    func restoreAndScan() {
        if folderAccess.restoreAccess() { scanFolder() }
    }

    func scanFolder() {
        guard let root = folderAccess.folderURL else { return }
        isScanning = true
        errorMessage = nil
        let extensions = supportedExtensions
        Task.detached(priority: .userInitiated) { [weak self] in
            var found: [AudioTrack] = []
            let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey]
            if let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) {
                for case let fileURL as URL in enumerator {
                    guard extensions.contains(fileURL.pathExtension.lowercased()),
                          let values = try? fileURL.resourceValues(forKeys: Set(keys)),
                          values.isRegularFile == true else { continue }
                    found.append(AudioTrack(url: fileURL, rootURL: root, fileSize: Int64(values.fileSize ?? 0)))
                }
            }
            found.sort { $0.relativePath.localizedStandardCompare($1.relativePath) == .orderedAscending }
            await MainActor.run {
                self?.tracks = found
                self?.isScanning = false
            }
        }
    }
}