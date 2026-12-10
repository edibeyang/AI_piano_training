import SwiftUI

/// 键盘连接状态 + 实时按键显示，放在曲库侧栏底部。
struct KeyboardStatusView: View {
    @ObservedObject var midiInput: MIDIInputManager
    @State private var showingBluetoothPicker = false

    var body: some View {
        Section("键盘") {
            HStack(spacing: 8) {
                Circle()
                    .fill(midiInput.isConnected ? Color.green : Color.secondary)
                    .frame(width: 10, height: 10)
                Text(
                    midiInput.isConnected
                        ? "已连接：\(midiInput.connectedDeviceName ?? "MIDI 设备")"
                        : "未连接键盘"
                )
                .font(.subheadline)
                Spacer()
                Button("连接键盘") { showingBluetoothPicker = true }
                    .font(.subheadline)
            }

            if !midiInput.pressedKeys.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(midiInput.pressedKeys) { key in
                            VStack(spacing: 2) {
                                Text(key.noteName)
                                    .font(.headline)
                                    .bold()
                                Text("力度 \(key.velocity)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.accentColor.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            } else if midiInput.isConnected {
                Text("已连接，弹一下琴试试")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("点“连接键盘”，在列表里选择你的电钢琴（如 PX-S1100）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $showingBluetoothPicker) {
            BluetoothMIDIPicker()
        }
        .onChange(of: showingBluetoothPicker) { _, isShowing in
            if !isShowing {
                // 从系统选择器回来后主动刷新一次输入源。
                midiInput.refreshSources()
            }
        }
    }
}
