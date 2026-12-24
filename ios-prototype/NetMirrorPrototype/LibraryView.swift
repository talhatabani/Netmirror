import AVKit
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @StateObject private var store = LocalMediaStore()
    @State private var selectedTab = LibraryTab.home
    @State private var query = ""
    @State private var isShowingImporter = false
    @State private var selectedItem: LocalMediaItem?
    @State private var itemToRemove: LocalMediaItem?

    private var visibleItems: [LocalMediaItem] {
        let tabItems: [LocalMediaItem]
        switch selectedTab {
        case .saved:
            tabItems = store.items.filter(\.isFavorite)
        case .videos, .home:
            tabItems = store.items
        case .recent:
            tabItems = store.items.filter { $0.lastPlayedAt != nil }.sorted {
                ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast)
            }
        }
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return tabItems }
        return tabItems.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        searchField
                        if selectedTab == .home { featuredCard }
                        libraryHeading
                        if visibleItems.isEmpty {
                            emptyState
                        } else {
                            mediaGrid
                        }
                        sourceNote
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 108)
                }
                tabBar
            }
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(isPresented: $isShowingImporter,
                          allowedContentTypes: [.movie, .video],
                          allowsMultipleSelection: true) { result in
                if case .success(let urls) = result { store.importFiles(urls) }
            }
            .sheet(item: $selectedItem) { item in
                MediaDetailSheet(item: item, store: store)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .confirmationDialog("Remove video from this library?", isPresented: Binding(
                get: { itemToRemove != nil },
                set: { if !$0 { itemToRemove = nil } }
            ), titleVisibility: .visible) {
                Button("Remove video", role: .destructive) {
                    if let itemToRemove { store.remove(itemToRemove) }
                    itemToRemove = nil
                }
                Button("Cancel", role: .cancel) { itemToRemove = nil }
            } message: {
                Text("The imported copy will be removed from this app.")
            }
            .alert("Library", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { store.errorMessage = nil }
            } message: {
                Text(store.errorMessage ?? "")
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(.red.gradient)
                Image(systemName: "play.fill").font(.headline.bold()).foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text("NETMIRROR").font(.headline.bold()).tracking(1.4)
                Text("Your personal library").font(.caption).foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Button { isShowingImporter = true } label: {
                Image(systemName: "plus").font(.headline.bold())
                    .foregroundStyle(.white).frame(width: 42, height: 42)
                    .background(.white.opacity(0.09), in: Circle())
            }
            .accessibilityLabel("Add videos from Files")
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.45))
            TextField("Search your videos", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(14)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
    }

    private var featuredCard: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 23).fill(
                LinearGradient(colors: [Color(red: 0.24, green: 0.1, blue: 0.3),
                                        Color(red: 0.07, green: 0.12, blue: 0.2), .black],
                               startPoint: .topTrailing, endPoint: .bottomLeading)
            )
            Image(systemName: "play.rectangle.on.rectangle.fill")
                .font(.system(size: 100, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.1))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(20)
            VStack(alignment: .leading, spacing: 9) {
                Text("YOUR VIDEOS").font(.caption2.bold()).tracking(2).foregroundStyle(.red)
                Text("Your library,\nyour way").font(.title.bold()).lineSpacing(1)
                Text("Play videos stored on your iPhone").font(.subheadline).foregroundStyle(.white.opacity(0.65))
                Button { isShowingImporter = true } label: {
                    Label("Add videos", systemImage: "plus")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(.red.gradient, in: Capsule())
                }
                .padding(.top, 5)
            }
            .padding(20)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 23))
    }

    private var libraryHeading: some View {
        HStack {
            Text(selectedTab == .saved ? "Saved videos" : selectedTab == .recent ? "Recently played" : "Your videos")
                .font(.title2.bold())
            Spacer()
            Text("\(visibleItems.count)")
                .font(.caption.bold()).foregroundStyle(.white.opacity(0.6))
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.white.opacity(0.08), in: Capsule())
        }
    }

    private var mediaGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(visibleItems) { item in
                Button { selectedItem = item } label: { MediaCard(item: item) }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            store.toggleFavorite(item)
                        } label: {
                            Label(item.isFavorite ? "Remove from Saved" : "Save video",
                                  systemImage: item.isFavorite ? "bookmark.slash" : "bookmark")
                        }
                        Button(role: .destructive) { itemToRemove = item } label: {
                            Label("Remove from library", systemImage: "trash")
                        }
                    }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 13) {
            Image(systemName: selectedTab == .saved ? "bookmark" : selectedTab == .recent ? "clock" : "film.stack")
                .font(.system(size: 38, weight: .light)).foregroundStyle(.white.opacity(0.55))
            Text(selectedTab == .saved ? "Nothing saved yet" : selectedTab == .recent ? "Nothing played yet" : "Your library is empty")
                .font(.headline)
            Text(selectedTab == .saved
                 ? "Save a video from its menu and it will appear here."
                 : selectedTab == .recent
                    ? "Videos you play will show up here."
                    : "Add a video from Files to start watching.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.58)).multilineTextAlignment(.center)
            if selectedTab != .saved && selectedTab != .recent {
                Button { isShowingImporter = true } label: {
                    Label("Choose videos", systemImage: "folder")
                        .font(.subheadline.bold()).padding(.horizontal, 16).padding(.vertical, 10)
                        .background(.red.gradient, in: Capsule())
                }
                .padding(.top, 3)
            }
        }
        .frame(maxWidth: .infinity).padding(.vertical, 34)
        .padding(.horizontal, 14)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20))
    }

    private var sourceNote: some View {
        Label("Only videos you add from Files are shown here.", systemImage: "lock.shield")
            .font(.caption).foregroundStyle(.white.opacity(0.45))
            .frame(maxWidth: .infinity).padding(.top, 3)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tab(.home, icon: "house.fill")
            tab(.videos, icon: "film")
            tab(.recent, icon: "clock")
            tab(.saved, icon: "bookmark")
        }
        .padding(.top, 12).padding(.bottom, 28)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
    }

    private func tab(_ tab: LibraryTab, icon: String) -> some View {
        Button { selectedTab = tab; query = "" } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                Text(tab.rawValue).font(.caption2.weight(.medium))
            }
            .foregroundStyle(selectedTab == tab ? .red : .white.opacity(0.55))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

private enum LibraryTab: String {
    case home = "Home"
    case videos = "Videos"
    case recent = "Recent"
    case saved = "Saved"
}

private struct MediaCard: View {
    let item: LocalMediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16).fill(
                    LinearGradient(colors: [Color.purple.opacity(0.65), Color.blue.opacity(0.18), .black.opacity(0.85)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                Image(systemName: "film")
                    .font(.system(size: 42, weight: .light)).foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if item.isFavorite {
                    Image(systemName: "bookmark.fill").font(.caption.bold()).foregroundStyle(.white)
                        .padding(8).background(.black.opacity(0.35), in: Circle()).padding(9)
                }
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 30)).foregroundStyle(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.5), radius: 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 145).clipShape(RoundedRectangle(cornerRadius: 16))
            Text(item.title).font(.subheadline.bold()).foregroundStyle(.white).lineLimit(2)
            Text(item.lastPlayedAt == nil ? "Added to library" : "Recently played")
                .font(.caption).foregroundStyle(.white.opacity(0.55))
        }
    }
}

private struct MediaDetailSheet: View {
    let item: LocalMediaItem
    @ObservedObject var store: LocalMediaStore
    @State private var isShowingPlayer = false

    private var currentItem: LocalMediaItem {
        store.items.first(where: { $0.id == item.id }) ?? item
    }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "film.fill").font(.system(size: 48)).foregroundStyle(.red)
            Text(item.title).font(.title2.bold()).multilineTextAlignment(.center)
            Text(item.fileURL.pathExtension.uppercased() + " · Stored on this iPhone")
                .font(.subheadline).foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button {
                    store.markPlayed(item)
                    isShowingPlayer = true
                } label: {
                    Label("Play", systemImage: "play.fill")
                        .font(.subheadline.bold()).frame(maxWidth: .infinity).padding(.vertical, 13)
                        .background(.red.gradient, in: RoundedRectangle(cornerRadius: 13))
                }
                Button { store.toggleFavorite(item) } label: {
                    Image(systemName: currentItem.isFavorite ? "bookmark.fill" : "bookmark")
                        .font(.headline).frame(width: 48, height: 44)
                        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))
                }
                .accessibilityLabel(currentItem.isFavorite ? "Remove from Saved" : "Save video")
            }
            .buttonStyle(.plain)
        }
        .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.05, green: 0.055, blue: 0.07))
        .fullScreenCover(isPresented: $isShowingPlayer) {
            LocalVideoPlayer(url: item.fileURL)
        }
    }
}

private struct LocalVideoPlayer: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.ignoresSafeArea()
            if let player {
                VideoPlayer(player: player).ignoresSafeArea()
            } else {
                ProgressView().tint(.white).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            Button {
                player?.pause()
                dismiss()
            } label: {
                Label("Close", systemImage: "xmark")
                    .font(.subheadline.bold()).padding(11)
                    .background(.black.opacity(0.6), in: Capsule())
            }
            .padding(.top, 16).padding(.leading, 16)
            .accessibilityLabel("Close video player")
        }
        .task {
            guard player == nil else { return }
            let newPlayer = AVPlayer(url: url)
            player = newPlayer
            newPlayer.play()
        }
        .onDisappear { player?.pause() }
    }
}
