import CoreAudioKit
import SwiftUI

/// iOS 系统蓝牙 MIDI 选择器（CABTMIDICentralViewController）。
///
/// BLE-MIDI 设备由系统管理，App 不能直接用 CoreBluetooth 扫描；
/// 用这个选择器配对后，设备会作为 CoreMIDI 输入源出现，
/// `MIDIInputManager` 会自动接上。选择器自带“完成”按钮可关闭。
struct BluetoothMIDIPicker: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> CABTMIDICentralViewController {
        CABTMIDICentralViewController()
    }

    func updateUIViewController(
        _ uiViewController: CABTMIDICentralViewController,
        context: Context
    ) {}
}
