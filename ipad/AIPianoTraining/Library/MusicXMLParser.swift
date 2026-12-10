import Foundation

/// 从 MusicXML 文件中提取乐曲元数据（标题、作曲家）。
/// 仅读取 <work-title> 和 <creator type="composer"> 两个字段，不做完整解析。
final class MusicXMLParser: NSObject {

    struct Metadata {
        var title: String
        var composer: String
    }

    private var currentElement = ""
    private var currentCreatorType = ""
    private var parsedTitle = ""
    private var parsedComposer = ""

    func parse(data: Data) -> Metadata {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        let title = parsedTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let composer = parsedComposer.trimmingCharacters(in: .whitespacesAndNewlines)
        return Metadata(
            title: title.isEmpty ? "未知曲目" : title,
            composer: composer.isEmpty ? "未知作曲家" : composer
        )
    }
}

// MARK: - XMLParserDelegate

extension MusicXMLParser: XMLParserDelegate {

    func parser(_ parser: XMLParser,
                didStartElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?,
                attributes: [String: String]) {
        currentElement = elementName
        if elementName == "creator" {
            currentCreatorType = attributes["type"] ?? ""
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        switch currentElement {
        case "work-title":
            parsedTitle += string
        case "creator" where currentCreatorType == "composer":
            parsedComposer += string
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?) {
        currentElement = ""
        if elementName == "creator" { currentCreatorType = "" }
    }
}
