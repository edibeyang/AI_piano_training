import Foundation
import UniformTypeIdentifiers

enum ImportError: LocalizedError {
    case unsupportedFormat(String)
    case fileReadFailed
    case copyFailed(Error)

    var errorDescription: String? {
        switch self {
        case .unsupportedFormat(let ext): return "不支持的文件格式：\(ext)"
        case .fileReadFailed:             return "文件读取失败"
        case .copyFailed(let err):        return "文件保存失败：\(err.localizedDescription)"
        }
    }
}

/// 将用户选择的乐谱文件导入 App 曲库。
/// 支持 .musicxml / .xml / .mxl / .mid / .midi。
final class ScoreImporter {

    static let supportedTypes: [UTType] = [
        .xml,           // .musicxml, .xml
        .midi,          // .mid, .midi
        UTType(filenameExtension: "mxl") ?? .data,
        UTType(filenameExtension: "musicxml") ?? .xml,
    ]

    private let scoresDirectory: URL

    init(scoresDirectory: URL? = nil) {
        self.scoresDirectory = scoresDirectory ?? Self.defaultScoresDirectory()
    }

    /// 导入文件：拷贝到 App 曲库目录，解析元数据，返回 Score。
    func importFile(at sourceURL: URL) throws -> Score {
        guard let format = Score.FileFormat.from(url: sourceURL) else {
            throw ImportError.unsupportedFormat(sourceURL.pathExtension)
        }

        let destURL = uniqueDestination(for: sourceURL)
        try copyFile(from: sourceURL, to: destURL)

        let metadata = extractMetadata(from: destURL, format: format)

        return Score(
            title: metadata.title,
            composer: metadata.composer,
            difficulty: .intermediate,
            genre: .classical,
            fileURL: destURL,
            fileFormat: format
        )
    }

    // MARK: - Private

    private func copyFile(from source: URL, to destination: URL) throws {
        let accessing = source.startAccessingSecurityScopedResource()
        defer { if accessing { source.stopAccessingSecurityScopedResource() } }

        do {
            try FileManager.default.createDirectory(at: scoresDirectory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
        } catch {
            throw ImportError.copyFailed(error)
        }
    }

    private func extractMetadata(from url: URL, format: Score.FileFormat) -> MusicXMLParser.Metadata {
        guard format == .musicXML || format == .mxl,
              let data = try? Data(contentsOf: url) else {
            let title = url.deletingPathExtension().lastPathComponent
            return MusicXMLParser.Metadata(title: title, composer: "未知作曲家")
        }
        return MusicXMLParser().parse(data: data)
    }

    private func uniqueDestination(for sourceURL: URL) -> URL {
        var dest = scoresDirectory.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: dest.path) {
            let name = sourceURL.deletingPathExtension().lastPathComponent
            let ext  = sourceURL.pathExtension
            dest = scoresDirectory.appendingPathComponent("\(name)_\(UUID().uuidString.prefix(6)).\(ext)")
        }
        return dest
    }

    private static func defaultScoresDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Scores", isDirectory: true)
    }
}
