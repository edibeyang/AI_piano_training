import XCTest
@testable import AIPianoTraining

final class ScoreImporterTests: XCTestCase {

    private var tempDir: URL!
    private var importer: ScoreImporter!

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        importer = ScoreImporter(scoresDirectory: tempDir)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
    }

    // MARK: - MusicXML 导入

    func test_importMusicXML_extractsMetadata() throws {
        let url = try writeTempFile(name: "test.musicxml", content: sampleMusicXML)
        let score = try importer.importFile(at: url)
        XCTAssertEqual(score.title, "月光奏鸣曲")
        XCTAssertEqual(score.composer, "贝多芬")
        XCTAssertEqual(score.fileFormat, .musicXML)
    }

    func test_importXML_recognisedAsMusicXML() throws {
        let url = try writeTempFile(name: "test.xml", content: sampleMusicXML)
        let score = try importer.importFile(at: url)
        XCTAssertEqual(score.fileFormat, .musicXML)
    }

    func test_importMusicXML_copiesFileToScoresDirectory() throws {
        let url = try writeTempFile(name: "piece.musicxml", content: sampleMusicXML)
        let score = try importer.importFile(at: url)
        XCTAssertTrue(FileManager.default.fileExists(atPath: score.fileURL!.path))
        XCTAssertTrue(score.fileURL!.path.hasPrefix(tempDir.path))
    }

    // MARK: - MIDI 导入

    func test_importMIDI_usesFilenameAsTitle() throws {
        let url = try writeTempFile(name: "moonlight.mid", content: Data([0x4D, 0x54, 0x68, 0x64]))
        let score = try importer.importFile(at: url)
        XCTAssertEqual(score.title, "moonlight")
        XCTAssertEqual(score.fileFormat, .midi)
    }

    func test_importDotMidi_recognised() throws {
        let url = try writeTempFile(name: "etude.midi", content: Data([0x4D, 0x54, 0x68, 0x64]))
        let score = try importer.importFile(at: url)
        XCTAssertEqual(score.fileFormat, .midi)
    }

    // MARK: - 不支持格式

    func test_unsupportedFormat_throwsError() throws {
        let url = try writeTempFile(name: "score.pdf", content: Data("%PDF".utf8))
        XCTAssertThrowsError(try importer.importFile(at: url)) { error in
            guard case ImportError.unsupportedFormat(let ext) = error else {
                XCTFail("Expected unsupportedFormat, got \(error)"); return
            }
            XCTAssertEqual(ext, "pdf")
        }
    }

    // MARK: - 重名文件不覆盖

    func test_duplicateFilename_doesNotOverwrite() throws {
        let url1 = try writeTempFile(name: "piece.musicxml", content: sampleMusicXML)
        let score1 = try importer.importFile(at: url1)

        let url2 = try writeTempFile(name: "piece.musicxml", content: sampleMusicXML)
        let score2 = try importer.importFile(at: url2)

        XCTAssertNotEqual(score1.fileURL, score2.fileURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: score1.fileURL!.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: score2.fileURL!.path))
    }

    // MARK: - Helpers

    private func writeTempFile(name: String, content: Data) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try content.write(to: url)
        return url
    }

    private var sampleMusicXML: Data {
        """
        <?xml version="1.0" encoding="UTF-8"?>
        <score-partwise version="4.0">
          <work><work-title>月光奏鸣曲</work-title></work>
          <identification>
            <creator type="composer">贝多芬</creator>
          </identification>
        </score-partwise>
        """.data(using: .utf8)!
    }
}
