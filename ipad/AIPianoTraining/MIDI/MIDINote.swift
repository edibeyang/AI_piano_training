import Foundation

/// 一条解析后的 MIDI 音符事件（Note On / Note Off）。
struct MIDINoteEvent: Equatable, Identifiable {
    var id: Int { noteNumber }

    /// MIDI 音符号 0...127（60 = 中央 C，C4）。
    let noteNumber: Int
    /// 力度 0...127。
    let velocity: Int
    /// MIDI 通道 0...15。
    let channel: Int
    /// true = 按下，false = 松开。力度为 0 的 Note On 按 Note Off 处理。
    let isNoteOn: Bool

    /// 音名，如 60 -> "C4"，61 -> "C#4"，69 -> "A4"。
    var noteName: String { MIDINoteParser.noteName(for: noteNumber) }
}

/// 纯函数：MIDI 字节解析与音名换算，不依赖 CoreMIDI，可单元测试。
enum MIDINoteParser {

    /// 解析一条 3 字节 MIDI 消息。只接受 Note On（0x9n）和 Note Off（0x8n），
    /// 力度为 0 的 Note On 按 Note Off 处理；其他消息或非法数值返回 nil。
    static func parse(status: UInt8, data1: UInt8, data2: UInt8) -> MIDINoteEvent? {
        guard data1 <= 127, data2 <= 127 else { return nil }
        let channel = Int(status & 0x0F)
        switch status & 0xF0 {
        case 0x90:
            return MIDINoteEvent(
                noteNumber: Int(data1),
                velocity: Int(data2),
                channel: channel,
                isNoteOn: data2 > 0
            )
        case 0x80:
            return MIDINoteEvent(
                noteNumber: Int(data1),
                velocity: Int(data2),
                channel: channel,
                isNoteOn: false
            )
        default:
            return nil
        }
    }

    /// 从一段原始 MIDI 字节流中提取所有音符事件。
    /// 支持多条消息连发、Running Status、以及混在其中的其他消息
    ///（CC、弯音、SysEx、实时消息等会被跳过）。
    static func parsePacketData(_ bytes: [UInt8]) -> [MIDINoteEvent] {
        var events: [MIDINoteEvent] = []
        var pendingStatus: UInt8?
        var pendingLength = 0
        var pendingData: [UInt8] = []
        var pendingIsSystem = false

        func dataLength(for status: UInt8) -> Int {
            switch status {
            case 0xF1, 0xF3: return 1
            case 0xF2: return 2
            case 0xF6: return 0
            default:
                switch status & 0xF0 {
                case 0x80, 0x90, 0xA0, 0xB0, 0xE0: return 2
                case 0xC0, 0xD0: return 1
                default: return 0
                }
            }
        }

        var index = bytes.startIndex
        while index < bytes.endIndex {
            let byte = bytes[index]
            index = bytes.index(after: index)

            if byte == 0xF0 {
                // SysEx：一直跳过到 0xF7（含）为止。
                while index < bytes.endIndex, bytes[index] != 0xF7 {
                    index = bytes.index(after: index)
                }
                if index < bytes.endIndex {
                    index = bytes.index(after: index)
                }
                continue
            }
            if byte >= 0xF8 {
                // 实时消息（时钟、开始/停止等）：单字节，可穿插在任何位置。
                continue
            }
            if byte >= 0x80 {
                // 新的状态字节。
                pendingStatus = byte
                pendingLength = dataLength(for: byte)
                pendingData = []
                pendingIsSystem = byte >= 0xF0
                if pendingLength == 0 {
                    pendingStatus = nil
                }
                continue
            }
            // 数据字节。
            guard let status = pendingStatus else { continue }
            pendingData.append(byte)
            if pendingData.count == pendingLength {
                if !pendingIsSystem,
                   let event = parse(
                    status: status,
                    data1: pendingData[0],
                    data2: pendingData.count > 1 ? pendingData[1] : 0
                   ) {
                    events.append(event)
                }
                pendingData = []
                if pendingIsSystem {
                    // 系统通用消息会取消 Running Status。
                    pendingStatus = nil
                }
            }
        }
        return events
    }

    /// 音符号转音名，60 = "C4"。非法数值也按同样规则换算，不抛错。
    static func noteName(for noteNumber: Int) -> String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let octave = noteNumber / 12 - 1
        let positiveRemainder = ((noteNumber % 12) + 12) % 12
        return "\(names[positiveRemainder])\(octave)"
    }
}

/// 维护当前按下键的集合。纯值类型，可单元测试。
struct LiveKeyTracker {
    private var pressedByNumber: [Int: MIDINoteEvent] = [:]

    mutating func apply(_ event: MIDINoteEvent) {
        if event.isNoteOn {
            pressedByNumber[event.noteNumber] = event
        } else {
            pressedByNumber.removeValue(forKey: event.noteNumber)
        }
    }

    mutating func apply(_ events: [MIDINoteEvent]) {
        for event in events {
            apply(event)
        }
    }

    /// 当前按下的键，按音高从低到高排列。
    var pressedKeys: [MIDINoteEvent] {
        pressedByNumber.values.sorted { $0.noteNumber < $1.noteNumber }
    }

    var isEmpty: Bool { pressedByNumber.isEmpty }
}
