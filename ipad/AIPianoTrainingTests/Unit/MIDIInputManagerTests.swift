import XCTest
@testable import AIPianoTraining

/// 只测不依赖真琴的初始状态：模拟器上没有 MIDI 输入源。
final class MIDIInputManagerTests: XCTestCase {

    func test_initialState_notConnected() {
        let manager = MIDIInputManager()
        XCTAssertFalse(manager.isConnected)
        XCTAssertTrue(manager.connectedSourceNames.isEmpty)
        XCTAssertNil(manager.connectedDeviceName)
    }

    func test_initialState_noPressedKeys() {
        let manager = MIDIInputManager()
        XCTAssertTrue(manager.pressedKeys.isEmpty)
    }

    func test_refreshSources_withoutDevices_staysDisconnected() {
        let manager = MIDIInputManager()
        manager.refreshSources()
        XCTAssertFalse(manager.isConnected)
    }
}
