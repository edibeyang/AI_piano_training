import Foundation

struct Score: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var composer: String
    var difficulty: Difficulty
    var genre: Genre
    var isFavorited: Bool = false
    var fileURL: URL?
    var fileFormat: FileFormat?

    enum FileFormat: String, Codable {
        case musicXML = "musicxml"
        case mxl      = "mxl"
        case midi     = "midi"

        static func from(url: URL) -> FileFormat? {
            switch url.pathExtension.lowercased() {
            case "musicxml", "xml": return .musicXML
            case "mxl":             return .mxl
            case "mid", "midi":     return .midi
            default:                return nil
            }
        }
    }

    enum Difficulty: String, CaseIterable, Codable, Comparable {
        case beginner    = "入门"
        case elementary  = "初级"
        case intermediate = "中级"
        case advanced    = "高级"
        case expert      = "专业"

        private var order: Int {
            switch self {
            case .beginner: return 0
            case .elementary: return 1
            case .intermediate: return 2
            case .advanced: return 3
            case .expert: return 4
            }
        }

        static func < (lhs: Difficulty, rhs: Difficulty) -> Bool {
            lhs.order < rhs.order
        }
    }

    enum Genre: String, CaseIterable, Codable {
        case classical = "古典"
        case jazz      = "爵士"
        case pop       = "流行"
        case folk      = "民谣"
        case etude     = "练习曲"
    }
}

extension Score {
    static let samples: [Score] = [
        Score(title: "月光奏鸣曲",      composer: "贝多芬",       difficulty: .advanced,      genre: .classical),
        Score(title: "致爱丽丝",        composer: "贝多芬",       difficulty: .elementary,    genre: .classical),
        Score(title: "土耳其进行曲",    composer: "莫扎特",       difficulty: .intermediate,  genre: .classical),
        Score(title: "夜的钢琴曲",      composer: "石进",         difficulty: .elementary,    genre: .pop,       isFavorited: true),
        Score(title: "肖邦夜曲 Op.9 No.2", composer: "肖邦",     difficulty: .advanced,      genre: .classical),
        Score(title: "练习曲 Op.10 No.1",  composer: "肖邦",     difficulty: .expert,        genre: .etude),
        Score(title: "童年的回忆",      composer: "理查德·克莱德曼", difficulty: .intermediate, genre: .pop,      isFavorited: true),
        Score(title: "哈农练习曲 No.1", composer: "哈农",         difficulty: .beginner,      genre: .etude),
    ]
}
