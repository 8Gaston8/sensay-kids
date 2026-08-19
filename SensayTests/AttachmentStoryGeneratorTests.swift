import XCTest
import PDFKit
@testable import Sensay

final class AttachmentStoryGeneratorTests: XCTestCase {
    func testBabyStoryIsShortRhythmicAndGuidesTheReader() async {
        let child = ChildProfile(nickname: "Milo", age: 1, favoriteWorld: .woodland)
        let story = await AttachmentStoryGenerator().generate(
            for: child,
            situation: "Milo is afraid to sleep",
            feeling: .afraid
        )

        XCTAssertEqual(story.pages.count, 5)
        XCTAssertTrue(story.pages.allSatisfy { $0.text.split(separator: " ").count <= 7 })
        XCTAssertTrue(story.pages.allSatisfy { $0.readingCue != nil })
        XCTAssertTrue(story.title.contains("Bedtime"))
    }

    func testChosenWorldChangesStoryLanguage() async {
        let generator = AttachmentStoryGenerator()
        let magicStory = await generator.generate(
            for: ChildProfile(nickname: "Milo", age: 4, favoriteWorld: .magic),
            situation: "Milo is afraid to sleep",
            feeling: .afraid
        )
        let spaceStory = await generator.generate(
            for: ChildProfile(nickname: "Milo", age: 4, favoriteWorld: .space),
            situation: "Milo is afraid to sleep",
            feeling: .afraid
        )

        XCTAssertTrue(magicStory.pages[0].text.contains("bright little kingdom"))
        XCTAssertTrue(spaceStory.pages[0].text.contains("ship among the stars"))
        XCTAssertNotEqual(magicStory.pages[0].text, spaceStory.pages[0].text)
    }

    func testVehiclesWorldShapesTheStorySetting() async {
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Milo", age: 4, favoriteWorld: .vehicles),
            situation: "Milo is nervous about preschool",
            feeling: .worried
        )

        XCTAssertTrue(story.pages[0].text.contains("cheerful town of winding roads"))
        XCTAssertEqual(story.world, .vehicles)
    }

    func testStoryLengthGrowsWithAge() async {
        let generator = AttachmentStoryGenerator()
        let baby = await generator.generate(
            for: ChildProfile(nickname: "Ari", age: 1, favoriteWorld: .ocean),
            situation: "A hard goodbye",
            feeling: .sad
        )
        let toddler = await generator.generate(
            for: ChildProfile(nickname: "Ari", age: 2, favoriteWorld: .ocean),
            situation: "A hard goodbye",
            feeling: .sad
        )
        let preschool = await generator.generate(
            for: ChildProfile(nickname: "Ari", age: 4, favoriteWorld: .ocean),
            situation: "A hard goodbye",
            feeling: .sad
        )

        XCTAssertLessThan(baby.pages.count, toddler.pages.count)
        XCTAssertLessThan(toddler.pages.count, preschool.pages.count)
    }

    func testAgeGroupsUseNonOverlappingDevelopmentalBands() {
        XCTAssertEqual(ChildProfile(nickname: "A", age: 0, favoriteWorld: .magic).ageBand, .baby)
        XCTAssertEqual(ChildProfile(nickname: "A", age: 1, favoriteWorld: .magic).ageBand, .baby)
        XCTAssertEqual(ChildProfile(nickname: "A", age: 2, favoriteWorld: .magic).ageBand, .toddler)
        XCTAssertEqual(ChildProfile(nickname: "A", age: 3, favoriteWorld: .magic).ageBand, .toddler)
        XCTAssertEqual(ChildProfile(nickname: "A", age: 4, favoriteWorld: .magic).ageBand, .preschool)
        XCTAssertEqual(ChildProfile(nickname: "A", age: 5, favoriteWorld: .magic).ageBand, .preschool)
    }

    func testBedtimeStoryStaysFocusedOnTheSituationAndPlan() async {
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Noa", age: 4, favoriteWorld: .neighborhood),
            situation: "Noa is afraid when the light goes out at bedtime",
            feeling: .afraid
        )
        let fullText = story.pages.map(\.text).joined(separator: " ").lowercased()

        XCTAssertTrue(fullText.contains("bedtime"))
        XCTAssertTrue(fullText.contains("song"))
        XCTAssertTrue(fullText.contains("door"))
        XCTAssertTrue(fullText.contains("plan"))
        XCTAssertEqual(story.pages.filter { $0.text.lowercased().contains("makes sense") }.count, 1)
    }

    func testEveryStoryValidatesAndReconnects() async {
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Noa", age: 5, favoriteWorld: .space),
            situation: "Noa is nervous about preschool",
            feeling: .worried
        )
        let fullText = story.pages.map(\.text).joined(separator: " ")

        XCTAssertTrue(fullText.contains("makes sense"))
        XCTAssertTrue(fullText.contains("with you"))
        XCTAssertFalse(story.parentPrompt.isEmpty)
        XCTAssertFalse(story.connectionActivity.isEmpty)
    }

    func testExamplesAreFilteredByDevelopmentalAge() {
        let ageTwoExamples = SituationPreset.all.filter { $0.isRelevant(for: 2) }
        let ids = Set(ageTwoExamples.map(\.id))

        XCTAssertTrue(ids.contains("bedtime"))
        XCTAssertTrue(ids.contains("new_sibling"))
        XCTAssertFalse(ids.contains("school_hit"))
        XCTAssertFalse(ids.contains("mistake"))
        XCTAssertFalse(ids.contains("pet_loss"))
    }

    func testPeerHurtStoryReturnsResponsibilityToAdults() async throws {
        let preset = try XCTUnwrap(SituationPreset.all.first { $0.id == "school_hit" })
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Maya", age: 6, favoriteWorld: .neighborhood),
            situation: preset.prompt,
            feeling: preset.feeling
        )

        XCTAssertTrue(story.title.contains("Gets Help at School"))
        XCTAssertTrue(story.connectionActivity.contains("safety plan"))
        XCTAssertTrue(story.pages.map(\.text).joined(separator: " ").contains("adults—not Maya—were responsible"))
    }

    func testNewSiblingGetsSpecificAttachmentRitual() async throws {
        let preset = try XCTUnwrap(SituationPreset.all.first { $0.id == "new_sibling" })
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Noa", age: 4, favoriteWorld: .space),
            situation: preset.prompt,
            feeling: preset.feeling
        )

        XCTAssertEqual(story.title, "Noa Makes Room for the Baby")
        XCTAssertTrue(story.connectionActivity.contains("daily ritual"))
    }

    @MainActor
    func testPDFExportContainsWholeBookAndWatermark() async throws {
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Milo", age: 4, favoriteWorld: .magic),
            situation: "Milo is afraid to sleep when I leave the room",
            feeling: .afraid
        )

        let url = try StoryPDFExporter.export(story)
        defer { try? FileManager.default.removeItem(at: url) }

        let document = try XCTUnwrap(PDFDocument(url: url))
        XCTAssertEqual(document.pageCount, story.pages.count + 2)
        let firstPageBounds = try XCTUnwrap(document.page(at: 0)?.bounds(for: .mediaBox))
        XCTAssertGreaterThan(firstPageBounds.width, firstPageBounds.height)
        XCTAssertTrue((document.string ?? "").contains("Sensay Kids — Test Edition"))
        XCTAssertTrue((document.string ?? "").contains(story.title))
    }

    func testSharingSituationCreatesTurnTakingGuidance() async {
        let story = await AttachmentStoryGenerator().generate(
            for: ChildProfile(nickname: "Milo", age: 3, favoriteWorld: .magic),
            situation: "My child does not want to share toys. I want to help them take turns.",
            feeling: .angry
        )

        XCTAssertEqual(story.title, "Milo and the Turn-Taking Plan")
        XCTAssertTrue(story.pages.contains { $0.text.contains("You can have a turn next") })
        XCTAssertTrue(story.connectionActivity.contains("Do not force"))
    }
}
