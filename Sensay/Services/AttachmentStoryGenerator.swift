import Foundation

protocol StoryGenerating: Sendable {
    func generate(for child: ChildProfile, situation: String, feeling: Feeling) async -> Story
}

struct AttachmentStoryGenerator: StoryGenerating {
    func generate(for child: ChildProfile, situation: String, feeling: Feeling) async -> Story {
        try? await Task.sleep(for: .milliseconds(650))

        let context = StoryContext(child: child, situation: situation, feeling: feeling)
        let pages: [StoryPage]

        switch child.ageBand {
        case .baby:
            pages = babyPages(context)
        case .toddler:
            pages = toddlerPages(context)
        case .preschool:
            pages = preschoolPages(context)
        case .earlyReader:
            pages = legacyReaderPages(context)
        }

        return Story(
            title: context.title,
            childName: child.nickname,
            ageBand: child.ageBand,
            situation: situation,
            feeling: feeling,
            world: child.favoriteWorld,
            pages: makePages(pages),
            parentPrompt: context.parentPrompt,
            connectionActivity: context.activity,
            parentGuidance: context.parentGuidance
        )
    }

    private func babyPages(_ context: StoryContext) -> [StoryPage] {
        [
            .init(text: context.babySituation, symbol: context.worldSymbol, readingCue: "Slow and simple"),
            .init(text: context.babyCall, symbol: context.feelingSymbol, emphasizedPhrase: context.hero, readingCue: "Pause and look"),
            .init(text: "I am here, \(context.hero).", symbol: "heart.fill", emphasizedPhrase: "I am here", readingCue: "Warm, low voice"),
            .init(text: context.babyAction, symbol: "figure.2.and.child.holdinghands", readingCue: "Add a gentle rhythm"),
            .init(text: context.babyEnding, symbol: "house.fill", emphasizedPhrase: "Together", readingCue: "Softly repeat")
        ]
    }

    private func toddlerPages(_ context: StoryContext) -> [StoryPage] {
        [
            .init(text: context.situationOpening, symbol: context.worldSymbol, readingCue: "Tell it plainly"),
            .init(text: context.immediateConsequence, symbol: context.feelingSymbol),
            .init(text: "\(context.hero) said, “\(context.childWords)”", symbol: "text.bubble.fill", emphasizedPhrase: context.childWords, readingCue: "Playful character voice"),
            .init(text: "The grown-up came close. “\(context.validationShort)”", symbol: "heart.fill", emphasizedPhrase: context.validationShort, readingCue: "Slow down"),
            .init(text: "First, \(context.firstStep)", symbol: "1.circle.fill"),
            .init(text: "Then, \(context.secondStep)", symbol: "2.circle.fill"),
            .init(text: context.groundedEnding, symbol: "house.fill", emphasizedPhrase: "together", readingCue: "End with confidence")
        ]
    }

    private func preschoolPages(_ context: StoryContext) -> [StoryPage] {
        [
            .init(text: "In \(context.worldSetting), \(context.situationOpening.lowercasedFirstLetter())", symbol: context.worldSymbol, readingCue: "Begin like a real story"),
            .init(text: context.immediateConsequence, symbol: context.feelingSymbol),
            .init(text: "\(context.hero) explained exactly what happened: “\(context.childWords)”", symbol: "text.bubble.fill", emphasizedPhrase: context.childWords, readingCue: "Playful character voice"),
            .init(text: "The grown-up listened. “\(context.validation)”", symbol: "heart.fill", emphasizedPhrase: context.validation, readingCue: "Warm and steady"),
            .init(text: "They made a plan. First, \(context.firstStep)", symbol: "1.circle.fill"),
            .init(text: "Next, \(context.secondStep)", symbol: "2.circle.fill"),
            .init(text: context.practiceLine, symbol: "arrow.triangle.2.circlepath"),
            .init(text: context.groundedEnding, symbol: "sun.max.fill", emphasizedPhrase: "together", readingCue: "Brighter voice")
        ]
    }

    private func legacyReaderPages(_ context: StoryContext) -> [StoryPage] {
        preschoolPages(context) + [
            .init(
                text: "\(context.hero) knew the difficult moment might happen again. Now there was a plan—and a trusted grown-up who would help.",
                symbol: "map.fill",
                emphasizedPhrase: "there was a plan"
            )
        ]
    }

    private func makePages(_ drafts: [StoryPage]) -> [StoryPage] {
        let palettes = PagePalette.allCases
        return drafts.enumerated().map { index, draft in
            StoryPage(
                text: draft.text,
                symbol: draft.symbol,
                palette: palettes[index % palettes.count],
                emphasizedPhrase: draft.emphasizedPhrase,
                readingCue: draft.readingCue
            )
        }
    }
}

private extension StoryPage {
    init(
        text: String,
        symbol: String,
        emphasizedPhrase: String? = nil,
        readingCue: String? = nil
    ) {
        self.init(
            text: text,
            symbol: symbol,
            palette: .peach,
            emphasizedPhrase: emphasizedPhrase,
            readingCue: readingCue
        )
    }
}

private struct StoryContext {
    let child: ChildProfile
    let situation: String
    let feeling: Feeling

    var hero: String { child.nickname.isEmpty ? "Little One" : child.nickname }
    var feelingWord: String { feeling.rawValue }
    var feelingSymbol: String { feeling.symbol }
    var worldSymbol: String { child.favoriteWorld.symbol }

    var worldSetting: String {
        switch child.favoriteWorld {
        case .magic: "a bright little kingdom"
        case .woodland: "a green woodland path"
        case .ocean: "a lively coral reef"
        case .vehicles: "a cheerful town of winding roads"
        case .space: "a small ship among the stars"
        case .neighborhood: "a familiar little neighborhood"
        }
    }

    var theme: SituationTheme {
        let text = situation.lowercased()
        if text.contains("hit") || text.contains("hurt") || text.contains("bull") { return .peerHurt }
        if text.contains("sister") || text.contains("brother") || text.contains("new baby") || text.contains("sibling") { return .newSibling }
        if text.contains("sleep") || text.contains("bed") || text.contains("dark") || text.contains("night") { return .bedtime }
        if text.contains("doctor") || text.contains("dentist") || text.contains("hospital") { return .medical }
        if text.contains("share") || text.contains("sharing") || text.contains("take turns") || text.contains("turn-taking") { return .sharing }
        if text.contains("friend") || text.contains("left out") || text.contains("include") { return .friendship }
        if text.contains("moving") || text.contains("new home") || text.contains("new school") || text.contains("first day") || text.contains("starting") { return .transition }
        if text.contains("leave") || text.contains("away") || text.contains("goodbye") || text.contains("separation") { return .separation }
        if text.contains("mistake") || text.contains("ashamed") || text.contains("try again") { return .mistake }
        if text.contains("pet") || text.contains("died") || text.contains("grief") { return .loss }
        if text.contains("angry") || text.contains("tantrum") { return .anger }
        return .general
    }

    var title: String {
        switch theme {
        case .bedtime: "\(hero) and the Bedtime Plan"
        case .peerHurt: "\(hero) Gets Help at School"
        case .newSibling: "\(hero) Makes Room for the Baby"
        case .separation: "\(hero) Knows When Grown-Up Returns"
        case .transition: "\(hero)’s First Day Plan"
        case .medical: "\(hero) Visits the Doctor"
        case .friendship: "\(hero) Finds a Place to Play"
        case .sharing: "\(hero) and the Turn-Taking Plan"
        case .mistake: "\(hero) Tries the Small Part Again"
        case .loss: "\(hero) Remembers a Beloved Pet"
        case .anger: "\(hero) Makes the Body Safe"
        case .general: "\(hero) and What Happened Today"
        }
    }

    var situationOpening: String {
        switch theme {
        case .bedtime: "It was bedtime. The light went out, and the room looked different."
        case .peerHurt: "Another child hit \(hero) at school. Hitting was not okay."
        case .newSibling: "A new baby was coming. The grown-ups were preparing tiny clothes and a little bed."
        case .separation: "It was time for a goodbye. The grown-up had to leave for a while."
        case .transition: "\(hero) arrived at a new place with unfamiliar people, rooms, and sounds."
        case .medical: "The day of the doctor visit arrived, with a waiting room and unfamiliar tools."
        case .friendship: "The other children were playing, but they did not make room for \(hero)."
        case .sharing: "\(hero) was playing with a favorite toy when another child reached for it."
        case .mistake: "\(hero) tried something difficult and made a mistake in the middle."
        case .loss: "\(hero)’s pet was no longer at home, and the familiar spot was empty."
        case .anger: "The plan changed. What \(hero) wanted could not happen."
        case .general: "Something difficult happened to \(hero) today."
        }
    }

    var immediateConsequence: String {
        switch theme {
        case .bedtime: "\(hero) called for the grown-up instead of lying alone with the dark."
        case .peerHurt: "\(hero) moved away and looked for a safe adult. Safety came first."
        case .newSibling: "\(hero) wondered which cuddles, games, and routines would still belong to them."
        case .separation: "\(hero) held on tightly and needed to know when the grown-up would return."
        case .transition: "\(hero) stopped at the doorway and looked carefully before going farther."
        case .medical: "\(hero) wanted to know what the doctor would do first, next, and last."
        case .friendship: "Being left out hurt. \(hero) stepped away instead of chasing the game."
        case .sharing: "\(hero) held the toy tightly. The grown-up came close before anyone grabbed or shouted."
        case .mistake: "\(hero) wanted to hide the work and never try that part again."
        case .loss: "\(hero) searched the usual places and noticed what was missing."
        case .anger: "\(hero)’s hands and feet needed help becoming safe before anything else."
        case .general: "\(hero) stopped and found a trusted grown-up who could listen."
        }
    }

    var childWords: String {
        switch theme {
        case .bedtime: "Please stay close while I settle."
        case .peerHurt: "I was hit. I need help to be safe."
        case .newSibling: "Will there still be special time for me?"
        case .separation: "Tell me when you are coming back."
        case .transition: "Show me what will happen first."
        case .medical: "Tell me before you touch my body."
        case .friendship: "I wanted to play, and they said no."
        case .sharing: "I am still using it. You can have a turn next."
        case .mistake: "I am afraid to try that part again."
        case .loss: "I keep looking for my pet."
        case .anger: "I am angry. Help me stop my body."
        case .general: "I want to tell you what happened."
        }
    }

    var validationShort: String { "I hear you. I’m staying close." }
    var validation: String { "It makes sense that you feel \(feelingWord). I’m here with you, and we can handle what happened together." }

    var firstStep: String {
        switch theme {
        case .bedtime: "they chose one song and one goodnight phrase."
        case .peerHurt: "they told the teacher exactly what happened."
        case .newSibling: "they chose a daily ten-minute ritual just for \(hero)."
        case .separation: "they made one short goodbye ritual."
        case .transition: "they looked at the first three parts of the new day."
        case .medical: "they asked what would happen before the visit began."
        case .friendship: "they told a caring adult what had happened."
        case .sharing: "the grown-up named whose turn it was without forcing the toy away."
        case .mistake: "they found the smallest part that could be tried again."
        case .loss: "they chose one favorite memory to keep nearby."
        case .anger: "they planted both feet and kept hands from hurting."
        case .general: "they named the most important part of what happened."
        }
    }

    var secondStep: String {
        switch theme {
        case .bedtime: "the door stayed a little open while \(hero) held something familiar."
        case .peerHurt: "the adults made a plan for who \(hero) could go to and how they would prevent more hitting."
        case .newSibling: "they practiced how \(hero) could ask for connection when the baby needed care."
        case .separation: "the grown-up described the return in child-sized time: after snack, after rest, or after dinner."
        case .transition: "they practiced only the first step and found the safe adult who would help."
        case .medical: "\(hero) chose a comfort object and one question to ask."
        case .friendship: "they found one welcoming person or another place to play."
        case .sharing: "they chose a clear finish point, then helped the next turn begin."
        case .mistake: "the grown-up stayed nearby while \(hero) tried only that small piece."
        case .loss: "they made a little place for a picture, drawing, or story about the pet."
        case .anger: "they waited for the body to slow before using words about the changed plan."
        case .general: "they chose one small next action and did it side by side."
        }
    }

    var practiceLine: String {
        switch theme {
        case .peerHurt: "They practiced saying, “Stop. I need a teacher.” The adults—not \(hero)—were responsible for stopping the hitting."
        case .bedtime: "They practiced the same bedtime order again: cuddle, song, goodnight, door a little open."
        case .sharing: "They practiced saying, “I am still using it. You can have a turn next,” while the grown-up helped both children wait."
        default: "They practiced the plan once, while everything was calm and the grown-up was nearby."
        }
    }

    var groundedEnding: String {
        switch theme {
        case .bedtime: "The room was still dark, but it was familiar again. \(hero) rested with the bedtime plan nearby."
        case .peerHurt: "The next school day had a clear safety plan. \(hero) knew which adult would help."
        case .newSibling: "When the baby arrived, \(hero)’s special ritual stayed on the family calendar."
        case .separation: "The grown-up left, the day continued, and the promised return came."
        case .transition: "\(hero) did the first part, then the next. The new place slowly became known."
        case .medical: "The visit happened one explained step at a time, with \(hero)’s comfort object close."
        case .friendship: "\(hero) found a safer place to play and knew whom to tell when exclusion hurt."
        case .sharing: "\(hero) learned that sharing can mean taking turns—and that a grown-up can help make the turns fair."
        case .mistake: "The small part was not perfect, but \(hero) had tried it again with help."
        case .loss: "The pet did not come back, but the family could return to the memory together."
        case .anger: "The plan was still changed. \(hero)’s body was safe, and the grown-up stayed for the hard part."
        case .general: "What happened mattered. \(hero) and the grown-up took the next step together."
        }
    }

    var babySituation: String {
        switch theme {
        case .bedtime: "Night-night. The room grows dark."
        case .peerHurt: "Ouch. Someone hit. Move away."
        case .newSibling: "A tiny baby is coming."
        case .separation: "Grown-up goes. Goodbye for now."
        case .transition: "A new place. New sounds."
        case .medical: "Doctor day. New room."
        case .friendship: "The children move away."
        case .sharing: "A favorite toy. Two children want it."
        case .mistake: "Oops. It did not work."
        case .loss: "The pet is not here."
        case .anger: "The plan changed. Big storm."
        case .general: "Something hard happened today."
        }
    }

    var babyCall: String {
        switch theme {
        case .bedtime: "\(hero) calls. Stay close."
        case .peerHurt: "\(hero) cries. Help, please."
        case .newSibling: "\(hero) needs a cuddle too."
        case .separation: "\(hero) reaches. Come back."
        default: "\(hero) looks for the grown-up."
        }
    }

    var babyAction: String {
        switch theme {
        case .bedtime: "Cuddle. Song. Door open."
        case .peerHurt: "Move away. Find safe arms."
        case .newSibling: "Baby cuddles. \(hero) cuddles."
        case .separation: "Wave goodbye. Return after snack."
        case .transition: "Look first. One step together."
        case .medical: "Hold close. Explain each step."
        case .friendship: "Come close. Find kind play."
        case .sharing: "One turn. Then the next turn."
        case .mistake: "Tiny try. Grown-up helps."
        case .loss: "Hold close. Remember the pet."
        case .anger: "Safe hands. Slow breath."
        case .general: "One small step together."
        }
    }

    var babyEnding: String {
        switch theme {
        case .bedtime: "Together. Quiet. Time to rest."
        case .separation: "Grown-up goes—and comes back."
        default: "Together. Safe. Grown-up stays close."
        }
    }

    var parentPrompt: String {
        switch theme {
        case .peerHurt: "Which grown-up should help you if this happens again?"
        case .newSibling: "What special time do you want us to protect?"
        case .friendship: "What did you wish the other children understood?"
        case .sharing: "What could tell us that your turn is finished?"
        case .loss: "Which memory would you like us to keep?"
        case .bedtime: "Which part of our bedtime plan helps most?"
        default: "Which part of the plan should we practice together?"
        }
    }

    var parentGuidance: [ParentGuidance] {
        switch theme {
        case .peerHurt:
            [
                .init(title: "Make safety concrete", body: "Listen calmly, write down what your child says, and ask the childcare team what they will do to prevent another incident."),
                .init(title: "Give simple words", body: "Practice: “Stop. I need a grown-up.” Make clear that adults—not your child—are responsible for stopping the hitting."),
                .init(title: "Reconnect after care", body: "Offer closeness and a familiar routine. Avoid repeated questioning once you have the information you need.")
            ]
        case .newSibling:
            [
                .init(title: "Explain what will actually change", body: "Describe the hospital, caregiver, visit, feeding, and homecoming only with details you know. Use child-sized time."),
                .init(title: "Protect one reliable ritual", body: "Choose a short daily moment that still belongs to (hero), even when the baby needs a great deal of care."),
                .init(title: "Invite, never burden", body: "Let (hero) help when they want to, but make love and belonging unconditional—not a reward for being helpful.")
            ]
        default:
            [
                .init(title: "Notice and name", body: "Begin with what happened and give the feeling simple, honest words before trying to solve it."),
                .init(title: "Stay close", body: "Use a calm voice and let your child feel that the relationship can hold this moment."),
                .init(title: "Practice one next step", body: activity)
            ]
        }
    }

    var activity: String {
        switch theme {
        case .bedtime: "Choose one song, one goodnight phrase, and where the grown-up will be. Keep the order the same for several nights."
        case .peerHurt: "Practice “I need help,” then make a concrete safety plan with the school or caregiver. Adults remain responsible for stopping harm."
        case .newSibling: "Put a short daily ritual for this child on the family calendar before the baby arrives."
        case .separation: "Use a short goodbye phrase and describe the return in child-sized time, such as “after snack.”"
        case .transition: "Draw the first three moments of the new experience and identify the safe adult at each stage."
        case .medical: "Let the child choose one comfort object and rehearse one question for the visit."
        case .friendship: "Role-play asking to join, hearing “no,” and finding a safe adult or another welcoming activity."
        case .sharing: "Practice one short turn with a timer, a finished task, or a simple phrase. Do not force an immediate handover; help both children wait safely."
        case .mistake: "Each of you names a recent mistake, then practice only the smallest difficult part."
        case .loss: "Choose one memory and place it somewhere the family can revisit without forcing conversation."
        case .anger: "Practice a body-safe pause: feet down, hands safe, and slow breathing before discussing the limit."
        case .general: "Retell what happened in three parts: what happened, who helped, and what you will try next."
        }
    }
}

private enum SituationTheme {
    case bedtime
    case peerHurt
    case newSibling
    case separation
    case transition
    case medical
    case friendship
    case sharing
    case mistake
    case loss
    case anger
    case general
}

private extension String {
    func lowercasedFirstLetter() -> String {
        guard let first else { return self }
        return first.lowercased() + dropFirst()
    }
}
