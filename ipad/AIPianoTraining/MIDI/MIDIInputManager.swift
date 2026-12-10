import CoreMIDI
import Foundation

/// CoreMIDI 输入：监听所有 MIDI 输入源（包括经蓝牙配对的电钢琴），
/// 把 Note On/Off 转成当前按下键的状态，供界面实时显示。
///
/// 蓝牙设备本身不在这里扫描：BLE-MIDI 设备由 iOS 系统管理，
/// 用户在 `BluetoothMIDIPicker`（系统选择器）里配对后，
/// 设备会作为 CoreMIDI 输入源出现，这里自动接上。
///
/// 线程安全：CoreMIDI 回调在任意线程触发，可变状态（`tracker`、
/// `connectedSources`）由 `stateLock` 保护；`@Published` 属性只在
/// 主线程更新。因此这里用 `@unchecked Sendable`。
final class MIDIInputManager: ObservableObject, @unchecked Sendable {

    /// 是否有 MIDI 输入源已连接。
    @Published private(set) var isConnected = false
    /// 已连接输入源的显示名（蓝牙配对后这里会出现 PX-S1100 之类的名字）。
    @Published private(set) var connectedSourceNames: [String] = []
    /// 当前按下的键，按音高从低到高排列。
    @Published private(set) var pressedKeys: [MIDINoteEvent] = []

    /// 第一个已连接设备的显示名，界面用。
    var connectedDeviceName: String? { connectedSourceNames.first }

    private var client = MIDIClientRef()
    private var inputPort = MIDIPortRef()
    private var connectedSources: Set<MIDIEndpointRef> = []
    private var tracker = LiveKeyTracker()
    private let stateLock = NSLock()

    init() {
        setup()
    }

    deinit {
        if inputPort != 0 {
            MIDIPortDispose(inputPort)
        }
        if client != 0 {
            MIDIClientDispose(client)
        }
    }

    /// 重新枚举并连接所有 MIDI 输入源。
    /// 系统选择器配对成功后，CoreMIDI 会发对象新增通知自动触发；
    /// 从选择器回来后界面也会主动调一次，双重保险。
    func refreshSources() {
        guard inputPort != 0 else { return }

        var newSources: Set<MIDIEndpointRef> = []
        var names: [String] = []
        for index in 0..<MIDIGetNumberOfSources() {
            let source = MIDIGetSource(index)
            guard source != 0 else { continue }
            newSources.insert(source)
            names.append(displayName(for: source) ?? "MIDI 设备 \(index + 1)")
        }

        var keysWereCleared = false
        stateLock.lock()
        for old in connectedSources where !newSources.contains(old) {
            MIDIPortDisconnectSource(inputPort, old)
        }
        for source in newSources where !connectedSources.contains(source) {
            MIDIPortConnectSource(inputPort, source, nil)
        }
        if !connectedSources.isSubset(of: newSources) {
            // 有输入源消失：它手里按下的键不可能再收到 Note Off，清空以免残留。
            tracker = LiveKeyTracker()
            keysWereCleared = true
        }
        connectedSources = newSources
        stateLock.unlock()

        let connected = !newSources.isEmpty
        DispatchQueue.main.async { [weak self] in
            self?.isConnected = connected
            self?.connectedSourceNames = names
            if keysWereCleared {
                self?.pressedKeys = []
            }
        }
    }

    // MARK: - CoreMIDI 安装

    private func setup() {
        var status = MIDIClientCreateWithBlock("AIPianoTraining" as CFString, &client) { [weak self] notification in
            self?.handleNotification(notification)
        }
        guard status == noErr else { return }

        status = MIDIInputPortCreateWithBlock(client, "Keyboard Input" as CFString, &inputPort) { [weak self] packetList, _ in
            self?.handlePacketList(packetList)
        }
        guard status == noErr else { return }

        refreshSources()
    }

    private func handleNotification(_ notification: UnsafePointer<MIDINotification>) {
        let messageID = notification.pointee.messageID
        if messageID == .msgObjectAdded || messageID == .msgObjectRemoved {
            refreshSources()
        }
    }

    private func handlePacketList(_ packetList: UnsafePointer<MIDIPacketList>) {
        var events: [MIDINoteEvent] = []
        var packet = packetList.pointee.packet
        for _ in 0..<packetList.pointee.numPackets {
            events.append(contentsOf: MIDINoteParser.parsePacketData(packetBytes(packet)))
            packet = MIDIPacketNext(&packet).pointee
        }
        guard !events.isEmpty else { return }

        stateLock.lock()
        tracker.apply(events)
        let pressed = tracker.pressedKeys
        stateLock.unlock()

        DispatchQueue.main.async { [weak self] in
            self?.pressedKeys = pressed
        }
    }

    // MARK: - 辅助

    private func packetBytes(_ packet: MIDIPacket) -> [UInt8] {
        withUnsafePointer(to: packet.data) { pointer in
            pointer.withMemoryRebound(to: UInt8.self, capacity: Int(packet.length)) { buffer in
                Array(UnsafeBufferPointer(start: buffer, count: Int(packet.length)))
            }
        }
    }

    private func displayName(for endpoint: MIDIEndpointRef) -> String? {
        var unmanaged: Unmanaged<CFString>?
        if MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &unmanaged) == noErr,
           let value = unmanaged?.takeRetainedValue() {
            return value as String
        }
        if MIDIObjectGetStringProperty(endpoint, kMIDIPropertyName, &unmanaged) == noErr,
           let value = unmanaged?.takeRetainedValue() {
            return value as String
        }
        return nil
    }
}
