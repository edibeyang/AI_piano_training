import XCTest
@testable import AIPianoTraining

final class LiveKeyTrackerTests: XCTestCase {

    private func noteOn(_ number: Int, velocity: Int = 100, channel: Int = 0) -> MIDINoteEvent {
        MIDINoteEvent(noteNumber: number, velocity: velocity, channel: channel, isNoteOn: true)
    }

    private func noteOff(_ number: Int, channel: Int = 0) -> MIDINoteEvent {
        MIDINoteEvent(noteNumber: number, velocity: 0, channel: channel, isNoteOn: false)
    }

    func test_initialState_empty() {
        XCTAssertTrue(LiveKeyTracker().isEmpty)
    }

    func test_press_addsKey() {
        var tracker = LiveKeyTracker()
        tracker.apply(noteOn(60))
        XCTAssertEqual(tracker.pressedKeys.map(\.noteNumber), [60])
    }

    func test_release_removesKey() {
        var tracker = LiveKeyTracker()
        tracker.apply(noteOn(60))
        tracker.apply(noteOff(60))
        XCTAssertTrue(tracker.isEmpty)
    }

    func test_velocityZeroNoteOn_releasesKey() {
        var tracker = LiveKeyTracker()
        tracker.apply(noteOn(60))
        tracker.apply(MIDINoteEvent(noteNumber: 60, velocity: 0, channel: 0, isNoteOn: false))
        XCTAssertTrue(tracker.isEmpty)
    }

    func test_releaseOfUnpressedKey_isNoOp() {
        var tracker = LiveKeyTracker()
        tracker.apply(noteOff(60))
        XCTAssertTrue(tracker.isEmpty)
    }

    func test_repress_updatesVelocity() {
        var tracker = LiveKeyTracker()
        tracker.apply(noteOn(60, velocity: 80))
        tracker.apply(noteOn(60, velocity: 110))
        XCTAssertEqual(tracker.pressedKeys.count, 1)
        XCTAssertEqual(tracker.pressedKeys.first?.velocity, 110)
    }

    func test_pressedKeys_sortedByPitch() {
        var tracker = LiveKeyTracker()
        tracker.apply([noteOn(72), noteOn(60), noteOn(67)])
        XCTAssertEqual(tracker.pressedKeys.map(\.noteNumber), [60, 67, 72])
        XCTAssertEqual(tracker.pressedKeys.map(\.noteName), ["C4", "G4", "C5"])
    }
}
