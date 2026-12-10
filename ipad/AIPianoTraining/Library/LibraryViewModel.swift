import Foundation

@MainActor
final class LibraryViewModel: ObservableObject {
    @Published var scores: [Score] = []
    @Published var searchText: String = ""
    @Published var selectedDifficulty: Score.Difficulty? = nil
    @Published var selectedGenre: Score.Genre? = nil
    @Published var showFavoritesOnly: Bool = false
    @Published var importError: ImportError?

    private let store: ScoreStore
    private let importer = ScoreImporter()

    init(store: ScoreStore = ScoreStore()) {
        self.store = store
        let imported = store.load().importedScores
        scores = Score.samples + loadBundledScores() + imported
    }

    // MARK: - Filtered

    var filteredScores: [Score] {
        scores.filter {
            matchesSearch($0) && matchesDifficulty($0) && matchesGenre($0) && matchesFavorites($0)
        }
    }

    var hasActiveFilters: Bool {
        selectedDifficulty != nil || selectedGenre != nil || showFavoritesOnly
    }

    // MARK: - Actions

    func toggleFavorite(_ score: Score) {
        guard let index = scores.firstIndex(where: { $0.id == score.id }) else { return }
        scores[index].isFavorited.toggle()
        if isImported(scores[index]) { persist() }
    }

    func importScore(from url: URL) {
        do {
            let score = try importer.importFile(at: url)
            scores.append(score)
            persist()
        } catch let error as ImportError {
            importError = error
        } catch {
            importError = .copyFailed(error)
        }
    }

    func clearFilters() {
        selectedDifficulty = nil
        selectedGenre = nil
        showFavoritesOnly = false
    }

    // MARK: - Private

    private func persist() {
        let state = ScoreLibraryState(importedScores: scores.filter { isImported($0) })
        store.save(state)
    }

    private func isImported(_ score: Score) -> Bool {
        guard let url = score.fileURL else { return false }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return url.path.hasPrefix(docs.path)
    }

    private func loadBundledScores() -> [Score] {
        let extensions = ["musicxml", "xml", "mxl", "mid", "midi"]
        let urls = extensions.flatMap {
            Bundle.main.urls(forResourcesWithExtension: $0, subdirectory: nil) ?? []
        }
        return urls.compactMap { url in
            guard !scores.contains(where: { $0.fileURL == url }) else { return nil }
            let format = Score.FileFormat.from(url: url) ?? .musicXML
            var meta = MusicXMLParser.Metadata(
                title: url.deletingPathExtension().lastPathComponent,
                composer: "未知作曲家"
            )
            if format == .musicXML, let data = try? Data(contentsOf: url) {
                meta = MusicXMLParser().parse(data: data)
            }
            return Score(title: meta.title, composer: meta.composer,
                         difficulty: .beginner, genre: .etude,
                         fileURL: url, fileFormat: format)
        }
    }

    private func matchesSearch(_ score: Score) -> Bool {
        guard !searchText.isEmpty else { return true }
        return score.title.localizedCaseInsensitiveContains(searchText)
            || score.composer.localizedCaseInsensitiveContains(searchText)
    }

    private func matchesDifficulty(_ score: Score) -> Bool {
        selectedDifficulty.map { score.difficulty == $0 } ?? true
    }

    private func matchesGenre(_ score: Score) -> Bool {
        selectedGenre.map { score.genre == $0 } ?? true
    }

    private func matchesFavorites(_ score: Score) -> Bool {
        showFavoritesOnly ? score.isFavorited : true
    }
}
