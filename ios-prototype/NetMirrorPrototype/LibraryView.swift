import SwiftUI

private struct MediaItem: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color
}

struct LibraryView: View {
    @State private var selectedTab = "Home"
    @State private var query = ""
    @State private var selectedItem: MediaItem?

    private let items = [
        MediaItem(id: 1, title: "The Long Road", subtitle: "Drama · 2025", symbol: "mountain.2.fill", tint: .indigo),
        MediaItem(id: 2, title: "After Midnight", subtitle: "Mystery · 2024", symbol: "moon.stars.fill", tint: .purple),
        MediaItem(id: 3, title: "Blue Horizon", subtitle: "Adventure · 2025", symbol: "water.waves", tint: .cyan),
        MediaItem(id: 4, title: "City Lights", subtitle: "Comedy · 2023", symbol: "building.2.fill", tint: .orange)
    ]

    private var filteredItems: [MediaItem] {
        guard !query.isEmpty else { return items }
        return items.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        searchField
                        featuredCard
                        HStack {
                            Text(selectedTab == "Series" ? "Series" : selectedTab == "Movies" ? "Movies" : "Popular")
                                .font(.title2.bold())
                            Spacer()
                            Button("See all") { selectedTab = "Movies" }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.red.opacity(0.9))
                        }
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(filteredItems) { item in
                                Button { selectedItem = item } label: { MediaCard(item: item) }
                                    .buttonStyle(.plain)
                            }
                        }
                        .padding(.bottom, 90)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                }
                VStack { Spacer(); tabBar }
                    .ignoresSafeArea(edges: .bottom)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedItem) { item in
                ItemSheet(item: item)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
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
                Text("Your watchlist").font(.caption).foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Button {} label: {
                Image(systemName: "person.crop.circle").font(.title2).foregroundStyle(.white.opacity(0.8))
            }
            .accessibilityLabel("Profile")
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.45))
            TextField("Search movies and series", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(14)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
    }

    private var featuredCard: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 23).fill(
                LinearGradient(colors: [Color(red: 0.24, green: 0.1, blue: 0.3), Color(red: 0.07, green: 0.12, blue: 0.2), .black], startPoint: .topTrailing, endPoint: .bottomLeading)
            )
            Image(systemName: "sparkles.tv.fill")
                .font(.system(size: 110, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.1))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(20)
            VStack(alignment: .leading, spacing: 9) {
                Text("FEATURED").font(.caption2.bold()).tracking(2).foregroundStyle(.red.opacity(0.95))
                Text("Find your next\nfavorite story").font(.title.bold()).lineSpacing(1)
                Text("Movies and series, all in one place").font(.subheadline).foregroundStyle(.white.opacity(0.65))
                Button {} label: {
                    Label("Explore", systemImage: "arrow.right")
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

    private var tabBar: some View {
        HStack(spacing: 0) {
            tab("Home", icon: "house.fill")
            tab("Movies", icon: "film")
            tab("Series", icon: "tv")
            tab("Saved", icon: "bookmark")
        }
        .padding(.top, 12).padding(.bottom, 28)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
    }

    private func tab(_ title: String, icon: String) -> some View {
        Button { selectedTab = title; query = "" } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                Text(title).font(.caption2.weight(.medium))
            }
            .foregroundStyle(selectedTab == title ? .red : .white.opacity(0.55))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

private struct MediaCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(
                    LinearGradient(colors: [item.tint.opacity(0.65), item.tint.opacity(0.14), Color.black.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                Image(systemName: item.symbol)
                    .font(.system(size: 42, weight: .light))
                    .foregroundStyle(.white.opacity(0.75))
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.5), radius: 8)
            }
            .frame(height: 145)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            Text(item.title).font(.subheadline.bold()).foregroundStyle(.white).lineLimit(1)
            Text(item.subtitle).font(.caption).foregroundStyle(.white.opacity(0.55))
        }
    }
}

private struct ItemSheet: View {
    let item: MediaItem

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: item.symbol).font(.system(size: 48)).foregroundStyle(item.tint)
            Text(item.title).font(.title2.bold())
            Text(item.subtitle).foregroundStyle(.secondary)
            Label("Playback integration comes after an authorized source is selected.", systemImage: "info.circle")
                .font(.footnote).multilineTextAlignment(.center).foregroundStyle(.secondary)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(Color(red: 0.05, green: 0.055, blue: 0.07))
        .preferredColorScheme(.dark)
    }
}
