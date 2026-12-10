import XCTest
@testable import AIPianoTraining

final class ScoreStoreTests: XCTestCase {
    var store: ScoreStore!
    var tempURL: URL!

    override func setUpWithError() throws {
        tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".json")
        store = ScoreStore(storeURL: tempURL)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempURL)
    }

    // MARK: - 初始状态

    func test_load_returnsEmptyStateWhenNoFile() {
        let state = store.load()
        XCTAssertTrue(state.importedScores.isEmpty)
    }

    // MARK: - 保存与读取

    func test_saveAndLoad_persistsImportedScores() {
        let score = Score(title: "测试曲", composer: "测试", difficulty: .beginner, genre: .pop)
        store.save(ScoreLibraryState(importedScores: [score]))

        let loaded = store.load()
        XCTAssertEqual(loaded.importedScores.count, 1)
        XCTAssertEqual(loaded.importedScores.first?.title, "测试曲")
        XCTAssertEqual(loaded.importedScores.first?.composer, "测试")
    }

    func test_saveAndLoad_preservesFavoriteState() {
        var score = Score(title: "收藏曲", composer: "A", difficulty: .intermediate, genre: .classical)
        score.isFavorited = true
        store.save(ScoreLibraryState(importedScores: [score]))

        let loaded = store.load()
        XCTAssertTrue(loaded.importedScores.first?.isFavorited == true)
    }

    func test_saveAndLoad_preservesFileURL() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test.musicxml")
        var score = Score(title: "有文件", composer: "B", difficulty: .advanced, genre: .etude)
        score.fileURL = url
        score.fileFormat = .musicXML
        store.save(ScoreLibraryState(importedScores: [score]))

        let loaded = store.load()
        XCTAssertEqual(loaded.importedScores.first?.fileURL, url)
        XCTAssertEqual(loaded.importedScores.first?.fileFormat, .musicXML)
    }

    func test_saveMultiple_allPersist() {
        let scores = (1...5).map {
            Score(title: "曲目\($0)", composer: "作曲家", difficulty: .beginner, genre: .pop)
        }
        store.save(ScoreLibraryState(importedScores: scores))
        XCTAssertEqual(store.load().importedScores.count, 5)
    }

    // MARK: - 覆盖保存

    func test_overwrite_replacesExistingState() {
        let first = Score(title: "旧曲", composer: "A", difficulty: .beginner, genre: .pop)
        store.save(ScoreLibraryState(importedScores: [first]))

        let second = Score(title: "新曲", composer: "B", difficulty: .advanced, genre: .classical)
        store.save(ScoreLibraryState(importedScores: [second]))

        let loaded = store.load()
        XCTAssertEqual(loaded.importedScores.count, 1)
        XCTAssertEqual(loaded.importedScores.first?.title, "新曲")
    }

    // MARK: - 损坏文件

    func test_corruptedFile_returnsEmptyState() throws {
        try "not valid json {{{}}}".write(to: tempURL, atomically: true, encoding: .utf8)
        let state = store.load()
        XCTAssertTrue(state.importedScores.isEmpty)
    }
}
