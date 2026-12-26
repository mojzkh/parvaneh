import Foundation

struct AudioTrack: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let relativePath: String
    let fileExtension: String
    let fileSize: Int64

    var displayTitle: String {
        URL(fileURLWithPath: name).deletingPathExtension().lastPathComponent
    }

    init(url: URL, rootURL: URL, fileSize: Int64) {
        self.id = url.standardizedFileURL.path
        self.name = url.lastPathComponent
        let root = rootURL.standardizedFileURL.path
        let full = url.standardizedFileURL.path
        self.relativePath = full.hasPrefix(root) ? String(full.dropFirst(root.count)).trimmingCharacters(in: CharacterSet(charactersIn: "/")) : url.lastPathComponent
        self.fileExtension = url.pathExtension.lowercased()
        self.fileSize = fileSize
    }
}