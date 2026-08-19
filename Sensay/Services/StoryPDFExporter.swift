import SwiftUI
import UIKit

@MainActor
enum StoryPDFExporter {
    static let watermark = "Sensay Kids — Test Edition"

    static func export(_ story: Story) throws -> URL {
        // Each landscape sheet is one complete illustrated story page.
        let pageRect = CGRect(x: 0, y: 0, width: 792, height: 612)
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextTitle as String: story.title,
            kCGPDFContextAuthor as String: watermark
        ]

        let filename = sanitizedFilename(story.title) + ".pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        try renderer.writePDF(to: url) { context in
            var pageNumber = 1
            drawCover(story, in: pageRect, context: context, pageNumber: pageNumber)

            for (index, page) in story.pages.enumerated() {
                pageNumber += 1
                drawStoryPage(
                    page,
                    story: story,
                    sceneIndex: index,
                    in: pageRect,
                    context: context,
                    pageNumber: pageNumber
                )
            }

            pageNumber += 1
            drawAfterStory(story, in: pageRect, context: context, pageNumber: pageNumber)

        }

        return url
    }

    private static func drawCover(
        _ story: Story,
        in rect: CGRect,
        context: UIGraphicsPDFRendererContext,
        pageNumber: Int
    ) {
        context.beginPage()
        fill(rect, color: UIColor(red: 0.98, green: 0.97, blue: 0.94, alpha: 1))

        drawText(
            "A Sensay Kids story for \(story.childName)",
            in: CGRect(x: 48, y: 46, width: 320, height: 34),
            font: .systemFont(ofSize: 18, weight: .semibold),
            color: pastelInk,
            alignment: .left
        )
        drawText(
            story.title,
            in: CGRect(x: 48, y: 92, width: 320, height: 150),
            font: .roundedSystemFont(ofSize: 36, weight: .bold),
            color: pastelInk,
            alignment: .left
        )

        drawStoryScene(
            sceneIndex: 5,
            in: CGRect(x: 410, y: 46, width: 334, height: 420),
            cornerRadius: 30
        )

        drawText(
            "A story about what happened, what comes next, and how \(story.childName) can meet the moment with a trusted grown-up.",
            in: CGRect(x: 48, y: 288, width: 320, height: 128),
            font: .roundedSystemFont(ofSize: 20, weight: .medium),
            color: secondaryInk,
            alignment: .left
        )
        drawText(
            "HOW TO READ   Character voice label: playful voice   •   Bold words: gentle emphasis",
            in: CGRect(x: 48, y: 438, width: 696, height: 30),
            font: .systemFont(ofSize: 13, weight: .semibold),
            color: accentCoral,
            alignment: .left
        )
        drawWatermark(in: rect, pageNumber: pageNumber)
    }

    private static func drawStoryPage(
        _ page: StoryPage,
        story: Story,
        sceneIndex: Int,
        in rect: CGRect,
        context: UIGraphicsPDFRendererContext,
        pageNumber: Int
    ) {
        context.beginPage()
        fill(rect, color: pdfColor(for: page.palette))

        let paperRect = CGRect(x: 28, y: 24, width: rect.width - 56, height: rect.height - 48)
        let paperPath = UIBezierPath(roundedRect: paperRect, cornerRadius: 12)
        UIColor(red: 1.0, green: 0.985, blue: 0.95, alpha: 1).setFill()
        paperPath.fill()

        drawStoryScene(
            sceneIndex: sceneIndex,
            in: CGRect(x: 229, y: 40, width: 334, height: 334),
            cornerRadius: 8
        )

        let fontSize: CGFloat
        switch story.ageBand {
        case .baby: fontSize = 31
        case .toddler: fontSize = 27
        case .preschool: fontSize = 23
        case .earlyReader: fontSize = 21
        }

        if page.readingCue?.localizedCaseInsensitiveContains("playful") == true {
            let badge = CGRect(x: 310, y: 392, width: 172, height: 28)
            let badgePath = UIBezierPath(roundedRect: badge, cornerRadius: 14)
            UIColor(red: 0.98, green: 0.89, blue: 0.87, alpha: 1).setFill()
            badgePath.fill()
            drawText(
                "♪  CHARACTER VOICE",
                in: badge.insetBy(dx: 8, dy: 6),
                font: .systemFont(ofSize: 10, weight: .bold),
                color: accentCoral,
                alignment: .center
            )
        }
        drawEmphasizedText(
            page.text,
            emphasizedPhrase: page.emphasizedPhrase,
            in: CGRect(x: 72, y: page.readingCue?.localizedCaseInsensitiveContains("playful") == true ? 432 : 402, width: rect.width - 144, height: 135),
            font: .roundedSystemFont(ofSize: fontSize, weight: story.ageBand == .baby ? .bold : .medium),
            boldFont: .roundedSystemFont(ofSize: fontSize, weight: .bold),
            color: pastelInk,
            alignment: .center
        )
        drawWatermark(in: rect, pageNumber: pageNumber)
    }

    private static func drawAfterStory(
        _ story: Story,
        in rect: CGRect,
        context: UIGraphicsPDFRendererContext,
        pageNumber: Int
    ) {
        context.beginPage()
        fill(rect, color: UIColor(red: 0.98, green: 0.97, blue: 0.94, alpha: 1))

        drawText(
            "After the story",
            in: CGRect(x: 48, y: 40, width: 696, height: 44),
            font: .roundedSystemFont(ofSize: 34, weight: .bold),
            color: pastelInk,
            alignment: .left
        )
        drawText(
            "Keep it gentle. Your child never has to answer.",
            in: CGRect(x: 48, y: 88, width: 696, height: 34),
            font: .systemFont(ofSize: 18, weight: .medium),
            color: secondaryInk,
            alignment: .left
        )

        let guidance = [
            ParentGuidance(title: "Ask gently", body: story.parentPrompt),
            ParentGuidance(title: "Try together", body: story.connectionActivity)
        ]
        for (index, item) in guidance.enumerated() {
            drawGuideCard(
                number: "\(index + 1)",
                title: item.title,
                body: item.body,
                frame: CGRect(x: 48, y: 158 + CGFloat(index) * 146, width: 696, height: 124),
                tint: [UIColor(red: 0.78, green: 0.70, blue: 0.86, alpha: 1), UIColor(red: 0.72, green: 0.80, blue: 0.71, alpha: 1)][index]
            )
        }
        drawText(
            "A shrug, a cuddle, or asking for the story again can also be a response.",
            in: CGRect(x: 48, y: 482, width: 696, height: 54),
            font: .systemFont(ofSize: 16, weight: .medium),
            color: secondaryInk,
            alignment: .left
        )
        drawWatermark(in: rect, pageNumber: pageNumber)
    }

    private static func drawGuideCard(
        number: String,
        title: String,
        body: String,
        frame: CGRect,
        tint: UIColor
    ) {
        let path = UIBezierPath(roundedRect: frame, cornerRadius: 24)
        UIColor.white.withAlphaComponent(0.78).setFill()
        path.fill()

        let numberRect = CGRect(x: frame.minX + 22, y: frame.minY + 20, width: 38, height: 38)
        tint.setFill()
        UIBezierPath(ovalIn: numberRect).fill()
        drawText(
            number,
            in: numberRect.insetBy(dx: 0, dy: 7),
            font: .systemFont(ofSize: 18, weight: .bold),
            color: .white,
            alignment: .center
        )
        drawText(
            title,
            in: CGRect(x: frame.minX + 78, y: frame.minY + 15, width: frame.width - 102, height: 28),
            font: .systemFont(ofSize: 20, weight: .bold),
            color: pastelInk,
            alignment: .left
        )
        drawText(
            body,
            in: CGRect(x: frame.minX + 78, y: frame.minY + 43, width: frame.width - 102, height: frame.height - 50),
            font: .systemFont(ofSize: 15, weight: .regular),
            color: secondaryInk,
            alignment: .left
        )
    }

    private static func drawStoryScene(
        sceneIndex: Int,
        in rect: CGRect,
        cornerRadius: CGFloat
    ) {
        guard let image = UIImage(named: "StoryScene\(min(sceneIndex + 1, 6))") else { return }
        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        if cornerRadius > 0 {
            UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).addClip()
        }
        image.draw(in: rect)
        context?.restoreGState()
    }

    private static func drawWatermark(in rect: CGRect, pageNumber: Int) {
        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.translateBy(x: rect.midX, y: rect.midY)
        context?.rotate(by: -.pi / 7)
        drawBrandMark(
            in: CGRect(x: -42, y: -74, width: 84, height: 84),
            alpha: 0.10
        )
        drawText(
            watermark,
            in: CGRect(x: -260, y: 11, width: 520, height: 46),
            font: .roundedSystemFont(ofSize: 32, weight: .bold),
            color: pastelInk.withAlphaComponent(0.075),
            alignment: .center
        )
        context?.restoreGState()

        drawBrandMark(
            in: CGRect(x: rect.midX - 106, y: rect.height - 51, width: 22, height: 22),
            alpha: 0.72
        )
        drawText(
            "\(watermark)   •   \(pageNumber)",
            in: CGRect(x: rect.midX - 81, y: rect.height - 48, width: 210, height: 22),
            font: .systemFont(ofSize: 12, weight: .semibold),
            color: secondaryInk.withAlphaComponent(0.64),
            alignment: .left
        )
    }

    private static func drawBrandMark(in rect: CGRect, alpha: CGFloat) {
        let renderer = ImageRenderer(
            content: SensayBrandMark()
                .frame(width: rect.width, height: rect.height)
        )
        renderer.scale = 2
        renderer.uiImage?.draw(in: rect, blendMode: .normal, alpha: alpha)
    }

    private static func drawText(
        _ text: String,
        in rect: CGRect,
        font: UIFont,
        color: UIColor,
        alignment: NSTextAlignment
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byWordWrapping
        paragraph.lineSpacing = 4
        (text as NSString).draw(
            with: rect,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph
            ],
            context: nil
        )
    }

    private static func drawEmphasizedText(
        _ text: String,
        emphasizedPhrase: String?,
        in rect: CGRect,
        font: UIFont,
        boldFont: UIFont,
        color: UIColor,
        alignment: NSTextAlignment
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byWordWrapping
        paragraph.lineSpacing = 4

        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph
            ]
        )
        if let emphasizedPhrase {
            let range = (text as NSString).range(of: emphasizedPhrase, options: .caseInsensitive)
            if range.location != NSNotFound {
                attributed.addAttribute(.font, value: boldFont, range: range)
            }
        }
        attributed.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
    }

    private static func fill(_ rect: CGRect, color: UIColor) {
        color.setFill()
        UIRectFill(rect)
    }

    private static func pdfColor(for palette: PagePalette) -> UIColor {
        switch palette {
        case .peach: UIColor(red: 0.98, green: 0.80, blue: 0.71, alpha: 1)
        case .sage: UIColor(red: 0.80, green: 0.90, blue: 0.76, alpha: 1)
        case .sky: UIColor(red: 0.77, green: 0.90, blue: 0.94, alpha: 1)
        case .lavender: UIColor(red: 0.88, green: 0.82, blue: 0.94, alpha: 1)
        case .honey: UIColor(red: 0.98, green: 0.89, blue: 0.65, alpha: 1)
        }
    }

    private static var pastelInk: UIColor {
        UIColor(red: 0.19, green: 0.22, blue: 0.22, alpha: 1)
    }

    private static var accentCoral: UIColor {
        UIColor(red: 0.82, green: 0.39, blue: 0.35, alpha: 1)
    }

    private static var secondaryInk: UIColor {
        UIColor(red: 0.38, green: 0.40, blue: 0.39, alpha: 1)
    }

    private static func sanitizedFilename(_ title: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(.whitespaces)
        let cleaned = title.unicodeScalars.map { allowed.contains($0) ? Character(String($0)) : "-" }
        return String(cleaned)
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "--", with: "-")
    }
}

private extension UIBezierPath {
    func apply(_ body: (UIBezierPath) -> Void) {
        body(self)
    }
}

private extension UIFont {
    static func roundedSystemFont(ofSize size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: descriptor, size: size)
    }
}
