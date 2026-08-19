import SwiftUI

struct StoryLibraryView: View {
    let model: AppModel

    var body: some View {
        ZStack {
            SensayBackground()

            if model.stories.isEmpty {
                ContentUnavailableView {
                    Label("Your stories will appear here", systemImage: "books.vertical")
                } description: {
                    Text("Stories you create will live here, ready for the repetition children often love.")
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(model.stories) { story in
                            NavigationLink(value: story) {
                                StoryRow(story: story)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(22)
                }
            }
        }
        .navigationTitle("Our stories")
        .navigationDestination(for: Story.self) { story in
            StoryReaderView(story: story)
        }
    }
}

private struct StoryRow: View {
    let story: Story

    var body: some View {
        HStack(spacing: 16) {
            StoryIllustrationView(
                world: story.world ?? .magic,
                moodSymbol: story.pages.first?.symbol
            )
            .frame(width: 82, height: 104)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                Text(story.title)
                    .font(.headline)
                    .foregroundStyle(SensayTheme.ink)
                    .multilineTextAlignment(.leading)
                Label(story.feeling.title, systemImage: story.feeling.symbol)
                    .font(.caption.bold())
                    .foregroundStyle(SensayTheme.coral)
                Text(story.createdAt, format: .dateTime.month(.abbreviated).day())
                    .font(.caption)
                    .foregroundStyle(SensayTheme.secondaryInk)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(SensayTheme.secondaryInk)
        }
        .padding(14)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
