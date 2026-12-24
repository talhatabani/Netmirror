import Foundation
import SwiftUI

struct LocalMediaItem: Identifiable, Codable, Equatable {
    let id: UUID
    let fileName: String
    let title: String
    let addedAt: Date
    var isFavorite: Bool
    var lastPlayedAt: Date?

    var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent(fileName)
    }
}

@MainActor
final class LocalMediaStore: ObservableObject {
    static let mediaDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("Library", isDirectory: true)

    @Published private(set) var items: [LocalMediaItem] = []
    @Published var errorMessage: String?

    private let indexURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("library-index.json")

    init() {
        do {
            try FileManager.default.createDirectory(at: Self.mediaDirectory, withIntermediateDirectories: true)
            let data = try Data(contentsOf: indexURL)
            items = try JSONDecoder().decode([LocalMediaItem].self, from: data)
                .filter { FileManager.default.fileExists(atPath: $0.fileURL.path) }
                .sorted { $0.addedAt > $1.addedAt }
        } catch {
            // A missing index is the normal first-launch state.
            items = []
        }
    }

    func importFiles(_ urls: [URL]) {
        do {
            try FileManager.default.createDirectory(at: Self.mediaDirectory, withIntermediateDirectories: true)
            for sourceURL in urls {
                let hasAccess = sourceURL.startAccessingSecurityScopedResource()
                defer { if hasAccess { sourceURL.stopAccessingSecurityScopedResource() } }

                let fileName = "\(UUID().uuidString)-\(sourceURL.lastPathComponent)"
                let destinationURL = Self.mediaDirectory.appendingPathComponent(fileName)
                try FileManager.default.copyItem(at: sourceURL, to: destinationURL)

                let title = sourceURL.deletingPathExtension().lastPathComponent
                    .replacingOccurrences(of: "_", with: " ")
                    .replacingOccurrences(of: "-", with: " ")
                items.insert(LocalMediaItem(id: UUID(), fileName: fileName, title: title,
                                            addedAt: Date(), isFavorite: false, lastPlayedAt: nil), at: 0)
            }
            try saveIndex()
        } catch {
            errorMessage = "Could not add this video. Check that the file is available and try again."
        }
    }

    func toggleFavorite(_ item: LocalMediaItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isFavorite.toggle()
        persistChanges()
    }

    func markPlayed(_ item: LocalMediaItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].lastPlayedAt = Date()
        persistChanges()
    }

    func remove(_ item: LocalMediaItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        do {
            try FileManager.default.removeItem(at: items[index].fileURL)
            items.remove(at: index)
            try saveIndex()
        } catch {
            errorMessage = "Could not remove this video from the library."
        }
    }

    private func persistChanges() {
        do { try saveIndex() }
        catch { errorMessage = "Your library changed, but its settings could not be saved." }
    }

    private func saveIndex() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(items).write(to: indexURL, options: .atomic)
    }
}
