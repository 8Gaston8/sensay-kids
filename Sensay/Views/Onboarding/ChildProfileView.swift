import SwiftUI

struct QuickStartView: View {
    let model: AppModel

    @State private var step: OnboardingStep = .connection
    @State private var nickname = ""
    @State private var ageBand: AgeBand = .toddler
    @State private var world: StoryWorld = .magic
    @FocusState private var nicknameFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                SensayBackground()

                ScrollView {
                    Group {
                        switch step {
                        case .connection:
                            AttachmentIntroduction {
                                move(to: .child)
                            }
                        case .child:
                            ChildDetailsStep(
                                nickname: $nickname,
                                ageBand: $ageBand,
                                world: $world,
                                nicknameFocused: $nicknameFocused,
                                onBack: { move(to: .connection) },
                                onContinue: saveChild
                            )
                        }
                    }
                    .frame(maxWidth: 720)
                    .padding(.horizontal, 22)
                    .padding(.top, 18)
                    .padding(.bottom, 36)
                    .frame(maxWidth: .infinity)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                }
                .scrollDismissesKeyboard(.interactively)
                .id(step)
            }
            .toolbar {
                ToolbarItem(placement: .principal) { SensayLogo(compact: true) }
            }
            .toolbarBackground(SensayTheme.paper.opacity(0.96), for: .navigationBar)
        }
    }

    private func move(to destination: OnboardingStep) {
        nicknameFocused = false
        withAnimation(.easeInOut(duration: 0.28)) { step = destination }
    }

    private func saveChild() {
        model.saveChild(ChildProfile(
            nickname: nickname.trimmingCharacters(in: .whitespacesAndNewlines),
            age: ageBand.representativeAge,
            favoriteWorld: world
        ))
    }
}

private enum OnboardingStep: Int {
    case connection
    case child
}

private struct AttachmentIntroduction: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            OnboardingProgress(current: 1)

            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 9) {
                    Text("A clearer way through everyday moments.")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(SensayTheme.ink)
                        .minimumScaleFactor(0.8)
                    Text("Guidance for parents. A story to share with kids.")
                        .font(.headline)
                        .foregroundStyle(SensayTheme.coral)
                }

                StoryCharacterView(world: .woodland, moodSymbol: "heart.fill")
                    .scaleEffect(0.56)
                    .frame(width: 112, height: 138)
            }

            Text("Tell us what happened and what you hope will happen next. Sensay Kids gives you practical guidance, then turns the same situation into a story you can use with your child.")
                .font(.title3)
                .foregroundStyle(SensayTheme.ink)
                .lineSpacing(5)

            SensayCard {
                VStack(alignment: .leading, spacing: 18) {
                    ConnectionPrinciple(
                        icon: "eye.fill",
                        color: SensayTheme.sky,
                        title: "A plan for you",
                        body: "Understand what to say, what to do, and one small step to practice together."
                    )
                    Divider()
                    ConnectionPrinciple(
                        icon: "heart.fill",
                        color: SensayTheme.coral,
                        title: "A story for your child",
                        body: "The same situation becomes clear, gentle language shaped for your child’s age and interests."
                    )
                    Divider()
                    ConnectionPrinciple(
                        icon: "book.closed.fill",
                        color: SensayTheme.sage,
                        title: "Guidance while you read",
                        body: "Simple cues show when to pause, emphasize a phrase, or bring a character to life with a playful voice."
                    )
                }
            }

            Label("No login. No child account. Stories stay on this device.", systemImage: "lock.fill")
                .font(.subheadline)
                .foregroundStyle(SensayTheme.secondaryInk)
                .lineSpacing(3)

            Button("Set up our guidance", action: onContinue)
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("onboarding_continue")
        }
    }
}

private struct ChildDetailsStep: View {
    @Binding var nickname: String
    @Binding var ageBand: AgeBand
    @Binding var world: StoryWorld
    var nicknameFocused: FocusState<Bool>.Binding
    let onBack: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            OnboardingProgress(current: 2)

            VStack(alignment: .leading, spacing: 8) {
                Text("Who is this story for?")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(SensayTheme.ink)
                Text("No account is needed. These details stay on this device and shape the words, pace, and pictures.")
                    .font(.body)
                    .foregroundStyle(SensayTheme.secondaryInk)
                    .lineSpacing(3)
            }

            SensayCard {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Nickname")
                        .font(.headline)
                    TextField("What should the hero be called?", text: $nickname)
                        .font(.title3.weight(.semibold))
                        .textInputAutocapitalization(.words)
                        .padding(15)
                        .background(SensayTheme.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .focused(nicknameFocused)
                        .accessibilityIdentifier("child_nickname")

                    Divider()

                    Text("Age group")
                        .font(.headline)

                    VStack(spacing: 10) {
                        ForEach(AgeBand.onboardingCases, id: \.self) { band in
                            AgeBandButton(band: band, isSelected: ageBand == band) {
                                ageBand = band
                            }
                        }
                    }
                    .accessibilityIdentifier("child_age_group")
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Choose the story world")
                    .font(.headline)
                Text("Choose what your child already loves. Its landscape, colors, and friendly character stay consistent from book to book.")
                    .font(.subheadline)
                    .foregroundStyle(SensayTheme.secondaryInk)

                LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: 12) {
                    ForEach(StoryWorld.allCases) { item in
                        WorldButton(world: item, isSelected: world == item) {
                            world = item
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Back", action: onBack)
                    .font(.headline)
                    .foregroundStyle(SensayTheme.ink)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 17)
                    .background(Color.white.opacity(0.78))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button("Continue to the situation", action: onContinue)
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                    .accessibilityIdentifier("save_child")
            }

            Label("Saved only on this device. No login is required.", systemImage: "lock.fill")
                .font(.footnote)
                .foregroundStyle(SensayTheme.secondaryInk)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

private struct OnboardingProgress: View {
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...2, id: \.self) { step in
                Capsule()
                    .fill(step <= current ? SensayTheme.coral : SensayTheme.ink.opacity(0.12))
                    .frame(maxWidth: step == current ? 50 : 22)
                    .frame(height: 6)
            }
            Spacer()
            Text("Step \(current) of 2")
                .font(.caption.bold())
                .foregroundStyle(SensayTheme.secondaryInk)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(current) of 2")
    }
}

private struct ConnectionPrinciple: View {
    let icon: String
    let color: Color
    let title: String
    let copy: String

    init(icon: String, color: Color, title: String, body: String) {
        self.icon = icon
        self.color = color
        self.title = title
        self.copy = body
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(color)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(copy)
                    .font(.subheadline)
                    .foregroundStyle(SensayTheme.secondaryInk)
            }
        }
    }
}

private struct AgeBandButton: View {
    let band: AgeBand
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? SensayTheme.coral : SensayTheme.secondaryInk)
                VStack(alignment: .leading, spacing: 3) {
                    Text(band.label)
                        .font(.headline)
                    Text(band.readingNote)
                        .font(.caption)
                        .foregroundStyle(isSelected ? SensayTheme.ink : SensayTheme.secondaryInk)
                }
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .background(isSelected ? SensayTheme.coral.opacity(0.14) : SensayTheme.paper)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? SensayTheme.coral : Color.clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct WorldButton: View {
    let world: StoryWorld
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            StoryWorldPreview(world: world)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? .white : .white.opacity(0.74))
                        .shadow(color: .black.opacity(0.25), radius: 3)
                        .padding(9)
                }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? SensayTheme.coral : .white.opacity(0.75), lineWidth: isSelected ? 3 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(world.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
