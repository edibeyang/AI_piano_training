import XCTest
@testable import AIPianoTraining

final class MIDINoteParserTests: XCTestCase {

    // MARK: - parse(status:data1:data2:)

    func test_parse_noteOn() {
        let event = MIDINoteParser.parse(status: 0x90, data1: 60, data2: 100)
        XCTAssertEqual(event?.noteNumber, 60)
        XCTAssertEqual(event?.velocity, 100)
        XCTAssertEqual(event?.channel, 0)
        XCTAssertEqual(event?.isNoteOn, true)
        XCTAssertEqual(event?.noteName, "C4")
    }

    func test_parse_noteOn_velocityZero_isNoteOff() {
        // MIDI 惯例：力度为 0 的 Note On 等同于 Note Off。
        let event = MIDINoteParser.parse(status: 0x90, data1: 60, data2: 0)
        XCTAssertEqual(event?.isNoteOn, false)
        XCTAssertEqual(event?.noteNumber, 60)
    }

    func test_parse_noteOff() {
        let event = MIDINoteParser.parse(status: 0x80, data1: 64, data2: 0)
        XCTAssertEqual(event?.noteNumber, 64)
        XCTAssertEqual(event?.isNoteOn, false)
    }

    func test_parse_channelPreserved() {
        let event = MIDINoteParser.parse(status: 0x9F, data1: 60, data2: 80)
        XCTAssertEqual(event?.channel, 15)
        XCTAssertEqual(event?.isNoteOn, true)
    }

    func test_parse_ignoresControlChange() {
        XCTAssertNil(MIDINoteParser.parse(status: 0xB0, data1: 7, data2: 100))
    }

    func test_parse_ignoresProgramChange() {
        XCTAssertNil(MIDINoteParser.parse(status: 0xC0, data1: 5, data2: 0))
    }

    func test_parse_rejectsNoteNumberAbove127() {
        XCTAssertNil(MIDINoteParser.parse(status: 0x90, data1: 128, data2: 100))
    }

    func test_parse_rejectsVelocityAbove127() {
        XCTAssertNil(MIDINoteParser.parse(status: 0x90, data1: 60, data2: 128))
    }

    // MARK: - noteName(for:)

    func test_noteName_middleC() {
        XCTAssertEqual(MIDINoteParser.noteName(for: 60), "C4")
    }

    func test_noteName_sharps() {
        XCTAssertEqual(MIDINoteParser.noteName(for: 61), "C#4")
        XCTAssertEqual(MIDINoteParser.noteName(for: 66), "F#4")
    }

    func test_noteName_a440() {
        XCTAssertEqual(MIDINoteParser.noteName(for: 69), "A4")
    }

    func test_noteName_rangeEdges() {
        XCTAssertEqual(MIDINoteParser.noteName(for: 0), "C-1")
        XCTAssertEqual(MIDINoteParser.noteName(for: 21), "A0")
        XCTAssertEqual(MIDINoteParser.noteName(for: 108), "C8")
        XCTAssertEqual(MIDINoteParser.noteName(for: 127), "G9")
    }

    // MARK: - parsePacketData(_:)

    func test_parsePacketData_multipleMessages() {
        let events = MIDINoteParser.parsePacketData([0x90, 60, 100, 0x90, 64, 90, 0x80, 60, 0])
        XCTAssertEqual(events.count, 3)
        XCTAssertEqual(events[0].noteNumber, 60)
        XCTAssertTrue(events[0].isNoteOn)
        XCTAssertEqual(events[1].noteNumber, 64)
        XCTAssertEqual(events[2].noteNumber, 60)
        XCTAssertFalse(events[2].isNoteOn)
    }

    func test_parsePacketData_ignoresNonNoteMessages() {
        // CC（0xB0）和弯音（0xE0）混在音符消息中间，应被跳过。
        let events = MIDINoteParser.parsePacketData([
            0xB0, 7, 100,
            0x90, 60, 100,
            0xE0, 0, 64,
            0x80, 60, 0,
        ])
        XCTAssertEqual(events.map(\.noteNumber), [60, 60])
        XCTAssertEqual(events.map(\.isNoteOn), [true, false])
    }

    func test_parsePacketData_runningStatus() {
        // 第二条消息省略状态字节，沿用上一次的 Note On。
        let events = MIDINoteParser.parsePacketData([0x90, 60, 100, 64, 90])
        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[1].noteNumber, 64)
        XCTAssertTrue(events[1].isNoteOn)
    }

    func test_parsePacketData_ignoresRealtimeBytes() {
        // 0xF8（时钟）可穿插在消息中间，不影响解析。
        let events = MIDINoteParser.parsePacketData([0x90, 0xF8, 60, 100, 0xF8, 0x80, 60, 0])
        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[0].noteNumber, 60)
        XCTAssertFalse(events[1].isNoteOn)
    }

    func test_parsePacketData_incompleteMessageIgnored() {
        // 只有状态字节 + 1 个数据字节，没有完整消息，不应产出事件也不应崩溃。
        XCTAssertEqual(MIDINoteParser.parsePacketData([0x90, 60]), [])
        XCTAssertEqual(MIDINoteParser.parsePacketData([0x90]), [])
        XCTAssertEqual(MIDINoteParser.parsePacketData([]), [])
    }

    func test_parsePacketData_strayDataBytesIgnored() {
        XCTAssertEqual(MIDINoteParser.parsePacketData([60, 100]), [])
    }

    func test_parsePacketData_sysExSkipped() {
        let events = MIDINoteParser.parsePacketData([
            0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7,
            0x90, 60, 100,
        ])
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].noteNumber, 60)
    }
}
