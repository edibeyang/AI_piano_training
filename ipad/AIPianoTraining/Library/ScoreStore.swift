import Foundation

struct ScoreLibraryState: Codable {
    var importedScores: [Score] = []
}

final class ScoreStore {
    let storeURL: URL

    init(storeURL: URL? = nil) {
        self.storeURL = storeURL ?? Self.defaultURL()
    }

    func load() -> ScoreLibraryState {
        guard let data = try? Data(contentsOf: storeURL),
              let state = try? JSONDecoder().decode(ScoreLibraryState.self, from: data)
        else { return ScoreLibraryState() }
        return state
    }

    func save(_ state: ScoreLibraryState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }

    private static func defaultURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("library_state.json")
    }
}
