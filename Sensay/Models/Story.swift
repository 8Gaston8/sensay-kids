import Foundation

struct Story: Codable, Identifiable, Hashable {
    let id: UUID
    let title: String
    let childName: String
    let ageBand: AgeBand
    let situation: String
    let feeling: Feeling
    let world: StoryWorld?
    let createdAt: Date
    let pages: [StoryPage]
    let parentPrompt: String
    let connectionActivity: String
    let parentGuidance: [ParentGuidance]?

    init(
        id: UUID = UUID(),
        title: String,
        childName: String,
        ageBand: AgeBand,
        situation: String,
        feeling: Feeling,
        world: StoryWorld? = nil,
        createdAt: Date = .now,
        pages: [StoryPage],
        parentPrompt: String,
        connectionActivity: String,
        parentGuidance: [ParentGuidance]? = nil
    ) {
        self.id = id
        self.title = title
        self.childName = childName
        self.ageBand = ageBand
        self.situation = situation
        self.feeling = feeling
        self.world = world
        self.createdAt = createdAt
        self.pages = pages
        self.parentPrompt = parentPrompt
        self.connectionActivity = connectionActivity
        self.parentGuidance = parentGuidance
    }
}

struct ParentGuidance: Codable, Identifiable, Hashable {
    let id: UUID
    let title: String
    let body: String

    init(id: UUID = UUID(), title: String, body: String) {
        self.id = id
        self.title = title
        self.body = body
    }
}

struct StoryPage: Codable, Identifiable, Hashable {
    let id: UUID
    let text: String
    let symbol: String
    let palette: PagePalette
    let emphasizedPhrase: String?
    let readingCue: String?

    init(
        id: UUID = UUID(),
        text: String,
        symbol: String,
        palette: PagePalette,
        emphasizedPhrase: String? = nil,
        readingCue: String? = nil
    ) {
        self.id = id
        self.text = text
        self.symbol = symbol
        self.palette = palette
        self.emphasizedPhrase = emphasizedPhrase
        self.readingCue = readingCue
    }
}

enum Feeling: String, Codable, CaseIterable, Identifiable {
    case afraid
    case angry
    case sad
    case worried
    case jealous
    case overwhelmed

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    var symbol: String {
        switch self {
        case .afraid: "moon.stars.fill"
        case .angry: "flame.fill"
        case .sad: "cloud.rain.fill"
        case .worried: "wind"
        case .jealous: "person.2.fill"
        case .overwhelmed: "wave.3.right"
        }
    }

    static func inferred(from situation: String) -> Feeling {
        let value = situation.lowercased()
        if value.range(of: "angry|tantrum|rage|frustrat|shout|kick", options: .regularExpression) != nil { return .angry }
        if value.range(of: "left out|exclude|lonely|sad|grief|died|missing", options: .regularExpression) != nil { return .sad }
        if value.range(of: "jealous|new baby|brother|sister|sibling", options: .regularExpression) != nil { return .jealous }
        if value.range(of: "overwhelm|too much|noisy|crowded", options: .regularExpression) != nil { return .overwhelmed }
        if value.range(of: "worried|nervous|change|separation|leave|goodbye", options: .regularExpression) != nil { return .worried }
        return .afraid
    }
}

enum PagePalette: String, Codable, CaseIterable {
    case peach
    case sage
    case sky
    case lavender
    case honey
}
