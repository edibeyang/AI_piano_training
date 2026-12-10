import XCTest
@testable import AIPianoTraining

@MainActor
final class LibraryViewModelTests: XCTestCase {
    var vm: LibraryViewModel!

    override func setUp() {
        super.setUp()
        vm = LibraryViewModel()
        vm.scores = [
            Score(title: "月光奏鸣曲",  composer: "贝多芬", difficulty: .advanced,     genre: .classical),
            Score(title: "致爱丽丝",    composer: "贝多芬", difficulty: .elementary,   genre: .classical),
            Score(title: "夜的钢琴曲",  composer: "石进",   difficulty: .elementary,   genre: .pop,       isFavorited: true),
            Score(title: "哈农练习曲",  composer: "哈农",   difficulty: .beginner,     genre: .etude),
        ]
    }

    // MARK: - 无筛选

    func test_noFilter_returnsAllScores() {
        XCTAssertEqual(vm.filteredScores.count, 4)
    }

    // MARK: - 搜索

    func test_searchByTitle_returnsMatch() {
        vm.searchText = "月光"
        XCTAssertEqual(vm.filteredScores.count, 1)
        XCTAssertEqual(vm.filteredScores.first?.title, "月光奏鸣曲")
    }

    func test_searchByComposer_returnsAllMatches() {
        vm.searchText = "贝多芬"
        XCTAssertEqual(vm.filteredScores.count, 2)
    }

    func test_searchNoMatch_returnsEmpty() {
        vm.searchText = "不存在的曲目xyz"
        XCTAssertTrue(vm.filteredScores.isEmpty)
    }

    func test_emptySearch_returnsAll() {
        vm.searchText = ""
        XCTAssertEqual(vm.filteredScores.count, 4)
    }

    // MARK: - 难度筛选

    func test_filterByDifficulty_returnsOnlyMatching() {
        vm.selectedDifficulty = .elementary
        XCTAssertEqual(vm.filteredScores.count, 2)
        XCTAssertTrue(vm.filteredScores.allSatisfy { $0.difficulty == .elementary })
    }

    func test_filterByDifficulty_noMatch_returnsEmpty() {
        vm.selectedDifficulty = .expert
        XCTAssertTrue(vm.filteredScores.isEmpty)
    }

    // MARK: - 风格筛选

    func test_filterByGenre_returnsOnlyMatching() {
        vm.selectedGenre = .classical
        XCTAssertEqual(vm.filteredScores.count, 2)
        XCTAssertTrue(vm.filteredScores.allSatisfy { $0.genre == .classical })
    }

    // MARK: - 收藏筛选

    func test_filterFavoritesOnly_returnsOnlyFavorited() {
        vm.showFavoritesOnly = true
        XCTAssertEqual(vm.filteredScores.count, 1)
        XCTAssertEqual(vm.filteredScores.first?.title, "夜的钢琴曲")
    }

    // MARK: - 组合筛选

    func test_combinedDifficultyAndGenre() {
        vm.selectedDifficulty = .elementary
        vm.selectedGenre = .classical
        XCTAssertEqual(vm.filteredScores.count, 1)
        XCTAssertEqual(vm.filteredScores.first?.title, "致爱丽丝")
    }

    func test_searchAndDifficultyCombined() {
        vm.searchText = "贝多芬"
        vm.selectedDifficulty = .advanced
        XCTAssertEqual(vm.filteredScores.count, 1)
        XCTAssertEqual(vm.filteredScores.first?.title, "月光奏鸣曲")
    }

    // MARK: - 收藏切换

    func test_toggleFavorite_setsFavorited() {
        let score = vm.scores[0]
        XCTAssertFalse(score.isFavorited)
        vm.toggleFavorite(score)
        XCTAssertTrue(vm.scores[0].isFavorited)
    }

    func test_toggleFavorite_clearsFavorited() {
        let score = vm.scores[2] // 夜的钢琴曲，已收藏
        XCTAssertTrue(score.isFavorited)
        vm.toggleFavorite(score)
        XCTAssertFalse(vm.scores[2].isFavorited)
    }

    func test_toggleFavorite_unknownId_doesNotCrash() {
        let unknown = Score(title: "不存在", composer: "无", difficulty: .beginner, genre: .pop)
        vm.toggleFavorite(unknown) // 不应崩溃，也不应修改任何值
        XCTAssertEqual(vm.scores.count, 4)
    }

    // MARK: - 清除筛选

    func test_clearFilters_resetsAll() {
        vm.selectedDifficulty = .advanced
        vm.selectedGenre = .classical
        vm.showFavoritesOnly = true
        vm.clearFilters()
        XCTAssertNil(vm.selectedDifficulty)
        XCTAssertNil(vm.selectedGenre)
        XCTAssertFalse(vm.showFavoritesOnly)
    }

    // MARK: - hasActiveFilters

    func test_hasActiveFilters_falseByDefault() {
        XCTAssertFalse(vm.hasActiveFilters)
    }

    func test_hasActiveFilters_trueWhenDifficultySet() {
        vm.selectedDifficulty = .advanced
        XCTAssertTrue(vm.hasActiveFilters)
    }

    func test_hasActiveFilters_trueWhenGenreSet() {
        vm.selectedGenre = .jazz
        XCTAssertTrue(vm.hasActiveFilters)
    }

    func test_hasActiveFilters_trueWhenFavoritesOnly() {
        vm.showFavoritesOnly = true
        XCTAssertTrue(vm.hasActiveFilters)
    }
}
