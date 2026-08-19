import Foundation

struct SituationPreset: Identifiable, Hashable {
    let id: String
    let title: String
    let prompt: String
    let feeling: Feeling
    let symbol: String
    let minimumAge: Int
    let maximumAge: Int
    let parentNote: String?

    func isRelevant(for age: Int) -> Bool {
        minimumAge...maximumAge ~= age
    }
}

extension SituationPreset {
    static let all: [SituationPreset] = [
        SituationPreset(
            id: "bedtime",
            title: "My child is afraid of the dark",
            prompt: "My child is afraid of the dark and calls for me at bedtime. I want them to feel safe and settle with a simple bedtime plan.",
            feeling: .afraid,
            symbol: "moon.stars.fill",
            minimumAge: 1,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "school_hit",
            title: "Another child hit my child",
            prompt: "Another child hit my child at school, and now my child feels unsafe about going back. I want to know how to respond and help them ask an adult for safety.",
            feeling: .afraid,
            symbol: "shield.lefthalf.filled",
            minimumAge: 3,
            maximumAge: 8,
            parentNote: "A story can help your child talk. An adult must still address safety with the school."
        ),
        SituationPreset(
            id: "new_sibling",
            title: "My child is getting a new sibling",
            prompt: "A new sister or brother is coming soon, and my child is worried there will be less love and attention. I want to prepare them for what will change and what will stay the same.",
            feeling: .jealous,
            symbol: "figure.and.child.holdinghands",
            minimumAge: 1,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "preschool_goodbye",
            title: "My child cries when I leave",
            prompt: "My child cries and holds on when I leave at preschool or with another caregiver. I want our goodbyes to feel predictable and safe.",
            feeling: .worried,
            symbol: "hand.wave.fill",
            minimumAge: 1,
            maximumAge: 5,
            parentNote: nil
        ),
        SituationPreset(
            id: "first_day",
            title: "My child is nervous about preschool",
            prompt: "My child is nervous about starting preschool and does not know what will happen. I want to help them understand the first parts of the day.",
            feeling: .worried,
            symbol: "backpack.fill",
            minimumAge: 2,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "friendship",
            title: "My child was left out of a game",
            prompt: "My child wanted to play, but the other children did not include them. I want to help them know what to say and where to find support.",
            feeling: .sad,
            symbol: "person.2.slash.fill",
            minimumAge: 3,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "big_anger",
            title: "My child gets angry when plans change",
            prompt: "My child gets very angry when the plan changes. I want to help them keep their body safe and understand the limit.",
            feeling: .angry,
            symbol: "flame.fill",
            minimumAge: 1,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "sharing",
            title: "My child does not want to share toys",
            prompt: "My child does not want to share toys and becomes upset when another child reaches for them. I want to help them take turns without forcing or shaming them.",
            feeling: .angry,
            symbol: "arrow.left.arrow.right.circle.fill",
            minimumAge: 2,
            maximumAge: 5,
            parentNote: nil
        ),
        SituationPreset(
            id: "doctor",
            title: "Afraid of the doctor",
            prompt: "My child is afraid of an upcoming doctor or dentist visit.",
            feeling: .afraid,
            symbol: "stethoscope",
            minimumAge: 1,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "moving",
            title: "Moving to a new home",
            prompt: "Our family is moving, and my child is sad and worried about leaving familiar people and places.",
            feeling: .sad,
            symbol: "house.and.flag.fill",
            minimumAge: 2,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "parent_away",
            title: "A parent is away",
            prompt: "A parent will be away for several days, and my child is worried about the separation.",
            feeling: .sad,
            symbol: "suitcase.rolling.fill",
            minimumAge: 1,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "mistake",
            title: "Made a mistake",
            prompt: "My child made a mistake and now feels ashamed or afraid to try again.",
            feeling: .sad,
            symbol: "pencil.and.scribble",
            minimumAge: 4,
            maximumAge: 8,
            parentNote: nil
        ),
        SituationPreset(
            id: "pet_loss",
            title: "Missing a pet",
            prompt: "Our pet died or is no longer with us, and my child is grieving and asking where the pet went.",
            feeling: .sad,
            symbol: "pawprint.fill",
            minimumAge: 3,
            maximumAge: 8,
            parentNote: nil
        )
    ]
}
