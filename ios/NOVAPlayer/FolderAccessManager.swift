import Foundation
import Combine

@MainActor
final class FolderAccessManager: ObservableObject {
    @Published private(set) var folderName: String?
    private let bookmarkKey = "nova.musicFolderBookmark"
    private(set) var folderURL: URL?

    func restoreAccess() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return false }
        do {
            var stale = false
            let url = try URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
            guard url.startAccessingSecurityScopedResource() else { return false }
            folderURL = url
            folderName = url.lastPathComponent
            if stale { try saveBookmark(for: url) }
            return true
        } catch {
            return false
        }
    }

    func acceptFolder(_ url: URL) throws {
        guard url.startAccessingSecurityScopedResource() else {
            throw NSError(domain: "NOVA.FolderAccess", code: 1, userInfo: [NSLocalizedDescriptionKey: "iOS اجازه دسترسی به این پوشه را نداد."])
        }
        do {
            try saveBookmark(for: url)
            let previousURL = folderURL
            folderURL = url
            folderName = url.lastPathComponent
            if previousURL?.standardizedFileURL != url.standardizedFileURL {
                previousURL?.stopAccessingSecurityScopedResource()
            } else {
                url.stopAccessingSecurityScopedResource()
            }
        } catch {
            url.stopAccessingSecurityScopedResource()
            throw error
        }
    }

    private func saveBookmark(for url: URL) throws {
        let data = try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
        UserDefaults.standard.set(data, forKey: bookmarkKey)
    }
}