import SwiftUI

struct ScorePanelView: View {
    let score: Score?
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var midiPlayer = MIDIPlayer()

    var body: some View {
        if let score {
            VStack(spacing: 0) {
                ScorePanelHeader(score: score, midiPlayer: midiPlayer)
                Divider()
                ScoreBodyView(score: score, darkMode: colorScheme == .dark)
            }
            .navigationTitle(score.title)
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: score) { midiPlayer.stop() }
        } else {
            ContentUnavailableView(
                "选择一首曲目",
                systemImage: "music.note",
                description: Text("从左侧曲库中选择一首曲目开始练习")
            )
        }
    }
}

// MARK: - Header

private struct ScorePanelHeader: View {
    let score: Score
    @ObservedObject var midiPlayer: MIDIPlayer

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(score.title).font(.title2).bold()
                Text(score.composer).font(.subheadline).foregroundStyle(.secondary)
            }

            Spacer()

            PlaybackButton(score: score, midiPlayer: midiPlayer)

            VStack(alignment: .trailing, spacing: 4) {
                Text(score.difficulty.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.12))
                    .foregroundStyle(Color.accentColor)
                    .clipShape(Capsule())
                Text(score.genre.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .alert("播放失败", isPresented: .init(
            get: { midiPlayer.loadError != nil },
            set: { _ in }
        )) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(midiPlayer.loadError ?? "")
        }
    }
}

private struct PlaybackButton: View {
    let score: Score
    @ObservedObject var midiPlayer: MIDIPlayer

    var body: some View {
        if score.fileFormat == .midi, let url = score.fileURL {
            Button {
                midiPlayer.play(url: url)
            } label: {
                Image(systemName: midiPlayer.isPlaying && midiPlayer.currentURL == url
                      ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(Color.accentColor)
            }
            .buttonStyle(.plain)
            .padding(.trailing, 8)
        } else if score.fileFormat == .musicXML || score.fileFormat == .mxl {
            Label("试听转换即将上线", systemImage: "clock")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.trailing, 8)
        }
    }
}

// MARK: - Body

private struct ScoreBodyView: View {
    let score: Score
    let darkMode: Bool

    var body: some View {
        if let url = score.fileURL,
           (score.fileFormat == .musicXML || score.fileFormat == .mxl),
           let data = try? Data(contentsOf: url) {
            ScoreWebView(musicXMLData: data, darkMode: darkMode)
        } else {
            ScoreUnavailableView(hasFile: score.fileURL != nil, isMidi: score.fileFormat == .midi)
        }
    }
}

private struct ScoreUnavailableView: View {
    let hasFile: Bool
    let isMidi: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: isMidi ? "waveform" : (hasFile ? "doc.badge.ellipsis" : "doc.badge.plus"))
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text(isMidi ? "MIDI 文件" : (hasFile ? "不支持预览此格式" : "暂无乐谱文件"))
                .font(.headline)
                .foregroundStyle(.secondary)
            Text(isMidi ? "点击右上角播放按钮试听" : (hasFile ? "乐谱渲染支持 MusicXML / .xml 格式" : "点击右上角导入 MusicXML 或 MIDI 文件"))
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    NavigationStack {
        ScorePanelView(score: Score.samples[0])
    }
}
