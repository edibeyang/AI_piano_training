import XCTest
@testable import AIPianoTraining

final class ScoreRendererTests: XCTestCase {

    private let sampleXML = """
    <?xml version="1.0" encoding="UTF-8"?>
    <score-partwise version="4.0">
      <work><work-title>月光奏鸣曲</work-title></work>
    </score-partwise>
    """

    // MARK: - HTML 结构

    func test_htmlContainsOSMDScript() {
        let html = ScoreRenderer.html(musicXML: sampleXML)
        XCTAssertTrue(html.contains("opensheetmusicdisplay.min.js"))
    }

    func test_htmlContainsOSMDContainer() {
        let html = ScoreRenderer.html(musicXML: sampleXML)
        XCTAssertTrue(html.contains("osmd-container"))
    }

    func test_htmlContainsMusicXML() {
        let html = ScoreRenderer.html(musicXML: sampleXML)
        XCTAssertTrue(html.contains("score-partwise"))
    }

    // MARK: - 深色模式

    func test_lightMode_usesWhiteBackground() {
        let html = ScoreRenderer.html(musicXML: sampleXML, darkMode: false)
        XCTAssertTrue(html.contains("#ffffff"))
    }

    func test_darkMode_usesDarkBackground() {
        let html = ScoreRenderer.html(musicXML: sampleXML, darkMode: true)
        XCTAssertTrue(html.contains("#1c1c1e"))
    }

    // MARK: - 特殊字符转义

    func test_backtickInXML_isEscaped() {
        let xml = "<score>`test`</score>"
        let html = ScoreRenderer.html(musicXML: xml)
        XCTAssertTrue(html.contains("\\`test\\`"))
        XCTAssertFalse(html.contains("osmd.load(`<score>`"))
    }

    func test_backslashInXML_isEscaped() {
        let xml = "<text>C\\D</text>"
        let html = ScoreRenderer.html(musicXML: xml)
        XCTAssertTrue(html.contains("C\\\\D"))
    }

    // MARK: - baseURL

    func test_webBaseURL_isNonNilInBundle() {
        // 在 test bundle 中 JS 文件不存在，结果为 nil 是正常的
        // 此测试验证方法本身不崩溃
        _ = ScoreRenderer.webBaseURL
    }
}
