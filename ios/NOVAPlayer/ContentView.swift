import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var library: AudioLibraryStore
    @EnvironmentObject private var player: AudioPlayerController
    @State private var showingFolderPicker = false
    @State private var searchText = ""
    @State private var showFavoritesOnly = false

    private var filteredTracks: [AudioTrack] {
        var result = showFavoritesOnly ? library.tracks.filter { library.isFavorite($0) } : library.tracks
        if !searchText.isEmpty {
            result = result.filter {
                $0.displayTitle.localizedCaseInsensitiveContains(searchText) ||
                $0.relativePath.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let folder = library.folderAccess.folderName {
                    HStack {
                        Image(systemName: "folder.fill")
                        Text(folder).font(.subheadline).lineLimit(1)
                        Spacer()
                        Text("\(library.tracks.count) آهنگ")
                            .font(.caption).foregroundStyle(.secondary)
                        Button("اسکن مجدد") { library.scanFolder() }
                    }
                    .padding()
                } else {
                    ContentUnavailableView("کتابخانه هنوز متصل نیست",
                        systemImage: "folder.badge.plus",
                        description: Text("پوشه jetAudio را از بخش On My iPhone انتخاب کنید. فایل‌ها کپی نمی‌شوند."))
                    Button("انتخاب پوشه موسیقی") { showingFolderPicker = true }
                        .buttonStyle(.borderedProminent)
                        .padding(.bottom, 20)
                }

                if library.isScanning {
                    ProgressView("در حال بررسی پوشه‌ها…").padding()
                }

                List(filteredTracks) { track in
                    HStack(spacing: 10) {
                        Button {
                            player.play(track, from: filteredTracks)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "music.note")
                                    .font(.title2)
                                    .foregroundStyle(.green)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(track.displayTitle).foregroundStyle(.primary)
                                    Text(track.relativePath).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer(minLength: 0)
                                if player.currentTrack?.id == track.id {
                                    Image(systemName: player.isPlaying ? "waveform" : "pause.fill")
                                        .foregroundStyle(.green)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            library.toggleFavorite(track)
                        } label: {
                            Image(systemName: library.isFavorite(track) ? "heart.fill" : "heart")
                                .foregroundStyle(library.isFavorite(track) ? .red : .secondary)
                                .frame(width: 34, height: 40)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(library.isFavorite(track) ? "حذف از علاقه‌مندی‌ها" : "افزودن به علاقه‌مندی‌ها")
                    }
                }
                .listStyle(.plain)

                if let track = player.currentTrack {
                    HStack(spacing: 18) {
                        Button { player.previous() } label: {
                            Image(systemName: "backward.end.fill").font(.title3)
                        }
                        Button { player.togglePlayback() } label: {
                            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title2).frame(width: 34)
                        }
                        Button { player.next() } label: {
                            Image(systemName: "forward.end.fill").font(.title3)
                        }
                        VStack(alignment: .leading) {
                            Text(track.displayTitle).font(.subheadline).lineLimit(1)
                            Text(track.relativePath).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                }
            }
            .navigationTitle("NOVA PLAYER")
            .searchable(text: $searchText, prompt: "جست‌وجوی آهنگ یا مسیر")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showFavoritesOnly.toggle()
                    } label: {
                        Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                    }
                    .accessibilityLabel(showFavoritesOnly ? "نمایش همه آهنگ‌ها" : "نمایش علاقه‌مندی‌ها")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingFolderPicker = true } label: { Image(systemName: "folder.badge.plus") }
                }
            }
            .fileImporter(isPresented: $showingFolderPicker, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
                do {
                    let urls = try result.get()
                    if let url = urls.first {
                        try library.folderAccess.acceptFolder(url)
                        library.scanFolder()
                    }
                } catch {
                    library.errorMessage = error.localizedDescription
                }
            }
            .alert("NOVA PLAYER", isPresented: Binding(
                get: { library.errorMessage != nil || player.errorMessage != nil },
                set: { if !$0 { library.errorMessage = nil; player.errorMessage = nil } }
            )) {
                Button("باشه", role: .cancel) { library.errorMessage = nil; player.errorMessage = nil }
            } message: {
                Text(library.errorMessage ?? player.errorMessage ?? "")
            }
            .task { library.restoreAndScan() }
        }
    }
}