import Foundation

struct ChildProfile: Codable, Identifiable, Hashable {
    let id: UUID
    var nickname: String
    var age: Int
    var favoriteWorld: StoryWorld

    init(id: UUID = UUID(), nickname: String, age: Int, favoriteWorld: StoryWorld) {
        self.id = id
        self.nickname = nickname
        self.age = age
        self.favoriteWorld = favoriteWorld
    }

    var ageBand: AgeBand {
        switch age {
        case ...1: .baby
        case 2...3: .toddler
        case 4...5: .preschool
        default: .earlyReader
        }
    }
}

enum AgeBand: String, Codable, CaseIterable {
    case baby
    case toddler
    case preschool
    // Kept so books created by earlier test builds continue to open.
    case earlyReader

    static let onboardingCases: [AgeBand] = [.baby, .toddler, .preschool]

    var label: String {
        switch self {
        case .baby: "0–2 years"
        case .toddler: "2–3 years"
        case .preschool: "4–5 years"
        case .earlyReader: "6–8 years"
        }
    }

    var readingNote: String {
        switch self {
        case .baby: "A rhythmic read-aloud script for the earliest years: a few words, repetition, and your reassuring voice."
        case .toddler: "Short, concrete sentences about what happens and what comes next."
        case .preschool: "A clear little plot, familiar details, and simple problem-solving."
        case .earlyReader: "A richer plot, emotional vocabulary, and room to reflect."
        }
    }

    var representativeAge: Int {
        switch self {
        case .baby: 1
        case .toddler: 2
        case .preschool: 4
        case .earlyReader: 6
        }
    }
}

enum StoryWorld: String, Codable, CaseIterable, Identifiable {
    case magic
    case woodland
    case ocean
    case vehicles
    case space
    case neighborhood

    var id: String { rawValue }

    var title: String {
        switch self {
        case .magic: "Magic"
        case .woodland: "Nature"
        case .ocean: "Ocean"
        case .vehicles: "Transportation"
        case .space: "Space"
        case .neighborhood: "Neighborhood"
        }
    }

    var symbol: String {
        switch self {
        case .magic: "wand.and.stars"
        case .woodland: "leaf.fill"
        case .ocean: "water.waves"
        case .vehicles: "bus.fill"
        case .space: "sparkles"
        case .neighborhood: "house.fill"
        }
    }
}
