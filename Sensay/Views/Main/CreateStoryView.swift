import SwiftUI

struct CreateStoryView: View {
    let model: AppModel
    let generator: any StoryGenerating

    @State private var customSituation = ""
    @State private var selectedPreset: SituationPreset?
    @State private var isGenerating = false
    @State private var generatedStory: Story?
    @FocusState private var isPromptFocused: Bool

    init(model: AppModel, generator: any StoryGenerating = AttachmentStoryGenerator()) {
        self.model = model
        self.generator = generator
    }

    var body: some View {
        ZStack {
            SensayBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    childSummary
                    situationEditor
                    examplesPicker
                    createButton
                    safetyNote
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 110)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationTitle("Guidance for today")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $generatedStory) { story in
            StoryReaderView(story: story)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What is happening today?")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(SensayTheme.ink)
            Text("Tell us what happened and what you hope will happen next. You will receive parent guidance and a story to use together.")
                .font(.body)
                .foregroundStyle(SensayTheme.secondaryInk)
                .lineSpacing(3)
        }
    }

    @ViewBuilder
    private var childSummary: some View {
        if let child = model.child {
            HStack(spacing: 14) {
                Image(systemName: child.favoriteWorld.symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(SensayTheme.sage)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("For \(child.nickname) · \(child.ageBand.label)")
                        .font(.headline)
                    Text(child.ageBand.readingNote)
                        .font(.caption)
                        .foregroundStyle(SensayTheme.secondaryInk)
                }
            }
        }
    }

    private var situationEditor: some View {
        SensayCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Describe the moment")
                    .font(.headline)
                Text("Use your own words: what happened, and what would you like to happen next?")
                    .font(.subheadline)
                    .foregroundStyle(SensayTheme.secondaryInk)
                TextEditor(text: $customSituation)
                    .frame(minHeight: 112)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .background(Color.white.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .focused($isPromptFocused)
                    .accessibilityIdentifier("situation_prompt")
                if customSituation.isEmpty {
                    Text("Example: My child is afraid of the dark and calls for me at bedtime. I want them to feel safe and settle with a simple routine.")
                        .font(.caption)
                        .foregroundStyle(SensayTheme.secondaryInk)
                }
            }
        }
        .onChange(of: customSituation) { _, newValue in
            if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                selectedPreset = nil
            }
        }
    }

    @ViewBuilder
    private var examplesPicker: some View {
        if let child = model.child {
            let examples = SituationPreset.all.filter { $0.isRelevant(for: child.age) }

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Or start with a common situation")
                        .font(.headline)
                    Spacer()
                    Text(child.ageBand.label)
                        .font(.caption.bold())
                        .foregroundStyle(SensayTheme.secondaryInk)
                }

                LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: 12) {
                    ForEach(examples) { preset in
                        SituationPresetButton(
                            preset: preset,
                            isSelected: selectedPreset?.id == preset.id
                        ) {
                            select(preset)
                        }
                    }
                }

                if let note = selectedPreset?.parentNote {
                    Label(note, systemImage: "exclamationmark.shield.fill")
                        .font(.footnote)
                        .foregroundStyle(SensayTheme.secondaryInk)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(SensayTheme.honey.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    private var createButton: some View {
        Button {
            isPromptFocused = false
            Task { await createStory() }
        } label: {
            HStack {
                if isGenerating {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "wand.and.stars")
                }
                Text(isGenerating ? "Preparing the guidance and story…" : "Create my parent guidance and story")
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(!canGenerate)
        .opacity(canGenerate ? 1 : 0.45)
        .accessibilityIdentifier("create_story")
    }

    private var safetyNote: some View {
        Label("Sensay Kids supports connection and conversation. It is not medical or mental-health advice.", systemImage: "heart.circle")
            .font(.caption)
            .foregroundStyle(SensayTheme.secondaryInk)
    }

    private var canGenerate: Bool {
        effectiveSituation.trimmingCharacters(in: .whitespacesAndNewlines).count >= 8 && !isGenerating
    }

    private var effectiveSituation: String {
        selectedPreset?.prompt ?? customSituation
    }

    private func select(_ preset: SituationPreset) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedPreset = preset
            customSituation = ""
            isPromptFocused = false
        }
    }

    @MainActor
    private func createStory() async {
        guard let child = model.child else { return }
        isGenerating = true
        let inferredFeeling = selectedPreset?.feeling ?? Feeling.inferred(from: effectiveSituation)
        let story = await generator.generate(for: child, situation: effectiveSituation, feeling: inferredFeeling)
        model.addStory(story)
        generatedStory = story
        isGenerating = false
    }
}

private struct SituationPresetButton: View {
    let preset: SituationPreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 13) {
                Image(systemName: preset.symbol)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : SensayTheme.coral)
                    .frame(width: 42, height: 42)
                    .background(isSelected ? Color.white.opacity(0.18) : SensayTheme.coral.opacity(0.10))
                    .clipShape(Circle())

                Text(preset.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(isSelected ? .white : SensayTheme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
            .background(isSelected ? SensayTheme.coral : Color.white.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.7) : SensayTheme.ink.opacity(0.06), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("preset_\(preset.id)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
