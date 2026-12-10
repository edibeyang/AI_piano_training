import XCTest
@testable import AIPianoTraining

@MainActor
final class MIDIPlayerTests: XCTestCase {
    var player: MIDIPlayer!

    override func setUp() {
        super.setUp()
        player = MIDIPlayer()
    }

    override func tearDown() {
        player.stop()
        super.tearDown()
    }

    // MARK: - 初始状态

    func test_initialState_notPlaying() {
        XCTAssertFalse(player.isPlaying)
    }

    func test_initialState_noCurrentURL() {
        XCTAssertNil(player.currentURL)
    }

    func test_initialState_noError() {
        XCTAssertNil(player.loadError)
    }

    // MARK: - stop()

    func test_stop_setsIsPlayingFalse() {
        player.stop()
        XCTAssertFalse(player.isPlaying)
    }

    func test_stop_clearsCurrentURL() {
        player.stop()
        XCTAssertNil(player.currentURL)
    }

    // MARK: - pause()

    func test_pause_setsIsPlayingFalse() {
        player.pause()
        XCTAssertFalse(player.isPlaying)
    }

    // MARK: - 无效文件

    func test_play_invalidURL_setsError() {
        let badURL = URL(fileURLWithPath: "/nonexistent/file.mid")
        player.play(url: badURL)
        XCTAssertNotNil(player.loadError)
        XCTAssertFalse(player.isPlaying)
    }

    func test_play_invalidURL_doesNotSetCurrentURL() {
        let badURL = URL(fileURLWithPath: "/nonexistent/file.mid")
        player.play(url: badURL)
        XCTAssertNil(player.currentURL)
    }
}
