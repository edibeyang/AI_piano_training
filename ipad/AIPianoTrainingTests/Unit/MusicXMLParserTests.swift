import XCTest
@testable import AIPianoTraining

final class MusicXMLParserTests: XCTestCase {

    private let parser = MusicXMLParser()

    // MARK: - 正常解析

    func test_parsesWorkTitleAndComposer() {
        let xml = musicXML(title: "月光奏鸣曲", composer: "贝多芬")
        let meta = parser.parse(data: xml)
        XCTAssertEqual(meta.title, "月光奏鸣曲")
        XCTAssertEqual(meta.composer, "贝多芬")
    }

    func test_trimsWhitespaceFromFields() {
        let xml = musicXML(title: "  致爱丽丝  ", composer: "  贝多芬  ")
        let meta = parser.parse(data: xml)
        XCTAssertEqual(meta.title, "致爱丽丝")
        XCTAssertEqual(meta.composer, "贝多芬")
    }

    // MARK: - 缺失字段

    func test_missingTitle_returnsPlaceholder() {
        let xml = musicXML(title: nil, composer: "肖邦")
        let meta = parser.parse(data: xml)
        XCTAssertEqual(meta.title, "未知曲目")
        XCTAssertEqual(meta.composer, "肖邦")
    }

    func test_missingComposer_returnsPlaceholder() {
        let xml = musicXML(title: "夜曲", composer: nil)
        let meta = parser.parse(data: xml)
        XCTAssertEqual(meta.title, "夜曲")
        XCTAssertEqual(meta.composer, "未知作曲家")
    }

    func test_emptyData_returnsPlaceholders() {
        let meta = parser.parse(data: Data())
        XCTAssertEqual(meta.title, "未知曲目")
        XCTAssertEqual(meta.composer, "未知作曲家")
    }

    // MARK: - 忽略非 composer 的 creator 类型

    func test_ignoresNonComposerCreator() {
        let xml = """
        <?xml version="1.0"?>
        <score-partwise>
          <work><work-title>夜曲</work-title></work>
          <identification>
            <creator type="lyricist">某词人</creator>
            <creator type="composer">肖邦</creator>
          </identification>
        </score-partwise>
        """.data(using: .utf8)!
        let meta = parser.parse(data: xml)
        XCTAssertEqual(meta.composer, "肖邦")
    }

    // MARK: - Helper

    private func musicXML(title: String?, composer: String?) -> Data {
        var titleTag = ""
        if let t = title { titleTag = "<work-title>\(t)</work-title>" }

        var composerTag = ""
        if let c = composer { composerTag = "<creator type=\"composer\">\(c)</creator>" }

        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <score-partwise version="4.0">
          <work>\(titleTag)</work>
          <identification>\(composerTag)</identification>
        </score-partwise>
        """
        return xml.data(using: .utf8)!
    }
}
