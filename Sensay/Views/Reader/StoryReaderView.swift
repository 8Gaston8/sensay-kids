import SwiftUI

struct StoryReaderView: View {
    let story: Story
    @State private var pageIndex = 0
    @State private var presentedSheet: ReaderSheet?
    @State private var exportError: String?

    var body: some View {
        ZStack {
            SensayTheme.readerBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                HStack {
                    Text(story.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                    Text("\(pageIndex + 1) / \(story.pages.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.68))
                }
                .padding(.horizontal, 22)

                HStack(spacing: 10) {
                    Label("Character voice", systemImage: "music.note")
                        .foregroundStyle(SensayTheme.coral)
                    Text("Bold words")
                        .bold()
                    Text("= gentle emphasis")
                        .foregroundStyle(.white.opacity(0.68))
                }
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(.white.opacity(0.10), in: Capsule())
                .accessibilityElement(children: .combine)
                .accessibilityLabel("How to read: Character voice means use a playful voice. Bold words mean gentle emphasis.")

                TabView(selection: $pageIndex) {
                    ForEach(Array(story.pages.enumerated()), id: \.element.id) { index, page in
                        BookPageView(
                            page: page,
                            ageBand: story.ageBand,
                            world: story.world ?? .magic,
                            sceneIndex: index
                        )
                            .tag(index)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: 880)
                            .frame(maxWidth: .infinity)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 18) {
                    Button {
                        withAnimation { pageIndex = max(pageIndex - 1, 0) }
                    } label: {
                        Image(systemName: "arrow.left")
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(BookControlStyle())
                    .disabled(pageIndex == 0)
                    .opacity(pageIndex == 0 ? 0.35 : 1)

                    VStack(spacing: 2) {
                        Text(pageIndex == story.pages.count - 1 ? "The end" : "Turn the page")
                            .font(.subheadline.bold())
                        Text("Page \(pageIndex + 1) of \(story.pages.count)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.62))
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        if pageIndex == story.pages.count - 1 {
                            presentedSheet = .parentGuide
                        } else {
                            withAnimation { pageIndex += 1 }
                        }
                    } label: {
                        Image(systemName: pageIndex == story.pages.count - 1 ? "checkmark" : "arrow.right")
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(BookControlStyle())
                    .accessibilityIdentifier("reader_next")
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 12)
            }
        }
        .toolbarBackground(SensayTheme.readerBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    preparePDF()
                } label: {
                    Label("Share PDF", systemImage: "square.and.arrow.up")
                }
                .accessibilityIdentifier("share_pdf")
            }
        }
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .parentGuide:
                ParentGuideSheet(story: story)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            case .share(let item):
                PDFShareSheet(story: story, item: item)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
        .alert("The PDF could not be created", isPresented: Binding(
            get: { exportError != nil },
            set: { if !$0 { exportError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(exportError ?? "Please try again.")
        }
    }

    private func preparePDF() {
        do {
            let url = try StoryPDFExporter.export(story)
            presentedSheet = .share(PDFShareItem(url: url))
        } catch {
            exportError = error.localizedDescription
        }
    }
}

private struct BookPageView: View {
    let page: StoryPage
    let ageBand: AgeBand
    let world: StoryWorld
    let sceneIndex: Int

    var body: some View {
        VStack(spacing: 0) {
            Image("StoryScene\(min(sceneIndex + 1, 6))")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(14)
                .background(Color(red: 1.0, green: 0.98, blue: 0.93))
                .accessibilityHidden(true)

            VStack(spacing: 12) {
                if page.readingCue?.localizedCaseInsensitiveContains("playful") == true {
                    Label("Character voice", systemImage: "music.note")
                        .font(.caption.bold())
                        .foregroundStyle(SensayTheme.coral)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(SensayTheme.coral.opacity(0.11), in: Capsule())
                }

                styledText
                    .font(textFont)
                    .foregroundStyle(SensayTheme.ink)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity, minHeight: textAreaHeight)
            .background(SensayTheme.paper)
            .overlay(alignment: .top) {
                Divider().opacity(0.45)
            }
        }
        .background(Color(red: 1.0, green: 0.98, blue: 0.93))
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 12, bottomTrailingRadius: 28, topTrailingRadius: 28))
        .overlay(alignment: .leading) {
            LinearGradient(
                colors: [.black.opacity(0.16), .white.opacity(0.20), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 20)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 12))
            .accessibilityHidden(true)
        }
        .shadow(color: .black.opacity(0.14), radius: 16, y: 9)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(page.text)
    }

    private var textFont: Font {
        switch ageBand {
        case .baby: .system(size: 32, weight: .bold, design: .rounded)
        case .toddler: .system(size: 27, weight: .semibold, design: .rounded)
        case .preschool: .system(size: 23, weight: .medium, design: .rounded)
        case .earlyReader: .system(size: 20, weight: .medium, design: .rounded)
        }
    }

    private var textAreaHeight: CGFloat {
        switch ageBand {
        case .baby: 200
        case .toddler: 190
        case .preschool, .earlyReader: 210
        }
    }

    private var styledText: Text {
        guard
            let phrase = page.emphasizedPhrase,
            let range = page.text.range(of: phrase, options: [.caseInsensitive])
        else {
            return Text(page.text)
        }

        let before = String(page.text[..<range.lowerBound])
        let emphasis = String(page.text[range])
        let after = String(page.text[range.upperBound...])
        return Text(before) + Text(emphasis).bold().foregroundColor(SensayTheme.coral) + Text(after)
    }
}

private enum ReaderSheet: Identifiable {
    case parentGuide
    case share(PDFShareItem)

    var id: String {
        switch self {
        case .parentGuide: "parent-guide"
        case .share(let item): item.id.uuidString
        }
    }
}

private struct PDFShareItem {
    let id = UUID()
    let url: URL
}

private struct PDFShareSheet: View {
    let story: Story
    let item: PDFShareItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                StoryIllustrationView(world: story.world ?? .magic, moodSymbol: story.feeling.symbol)
                    .frame(height: 124)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(spacing: 7) {
                    Text(story.title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    Text("The PDF includes your parent guidance, the illustrated story, and the after-story guide.")
                        .font(.subheadline)
                        .foregroundStyle(SensayTheme.secondaryInk)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Label("Every illustrated page carries the Sensay Kids logo watermark.", systemImage: "checkmark.seal.fill")
                    .font(.footnote)
                    .foregroundStyle(SensayTheme.secondaryInk)

                ShareLink(
                    item: item.url,
                    subject: Text(story.title),
                    message: Text("A Sensay Kids story for \(story.childName)"),
                    preview: SharePreview(story.title)
                ) {
                    Label("Share or save PDF", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("share_pdf_confirm")
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SensayTheme.paper)
            .navigationTitle("Save or print the story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

private struct BookControlStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .background(Color.white.opacity(configuration.isPressed ? 0.25 : 0.14))
            .clipShape(Circle())
    }
}

private struct ParentGuideSheet: View {
    let story: Story
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Label("After the story", systemImage: "heart.fill")
                        .font(.title2.bold())
                        .foregroundStyle(SensayTheme.coral)

                    GuideBlock(number: "1", title: "Ask gently", body: story.parentPrompt, color: SensayTheme.lavender)
                    GuideBlock(number: "2", title: "Try together", body: story.connectionActivity, color: SensayTheme.sage)

                    Text("Do not press for an answer. A shrug, a cuddle, or asking for the story again can also be a response.")
                        .font(.footnote)
                        .foregroundStyle(SensayTheme.secondaryInk)
                }
                .padding(22)
            }
            .background(SensayTheme.paper)
            .navigationTitle("After the story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct GuideBlock: View {
    let number: String
    let title: String
    let copy: String
    let color: Color

    init(number: String, title: String, body: String, color: Color) {
        self.number = number
        self.title = title
        self.copy = body
        self.color = color
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(color)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline)
                Text(copy)
                    .font(.body)
                    .foregroundStyle(SensayTheme.secondaryInk)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
