import SwiftUI

struct ParentCornerView: View {
    let model: AppModel
    @State private var showResetConfirmation = false

    var body: some View {
        ZStack {
            SensayBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("You are the safe place.")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(SensayTheme.ink)
                        Text("Sensay Kids offers language, practical guidance, and stories. Your attention, warmth, and repair bring them to life.")
                            .foregroundStyle(SensayTheme.secondaryInk)
                            .lineSpacing(3)
                    }

                    SensayCard {
                        VStack(alignment: .leading, spacing: 16) {
                            ParentPrinciple(icon: "eye.fill", title: "Notice", body: "Begin with what you see, without judgment.")
                            Divider()
                            ParentPrinciple(icon: "text.bubble.fill", title: "Name", body: "Give the feeling simple, honest words.")
                            Divider()
                            ParentPrinciple(icon: "heart.fill", title: "Stay", body: "Let the child feel that the relationship can hold the emotion.")
                            Divider()
                            ParentPrinciple(icon: "shoeprints.fill", title: "Try", body: "Choose one small next step together.")
                        }
                    }

                    SensayCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Label("Make the story a routine", systemImage: "book.closed.fill")
                                .font(.headline)
                                .foregroundStyle(SensayTheme.coral)
                            ParentPrinciple(icon: "mappin.and.ellipse", title: "Same place", body: "Choose one comfortable reading spot when you can.")
                            Divider()
                            ParentPrinciple(icon: "repeat", title: "Familiar opening", body: "Begin with the same small phrase so the child knows what comes next.")
                            Divider()
                            ParentPrinciple(icon: "questionmark.bubble.fill", title: "One gentle question", body: "Pause once and let the child notice, predict, or connect the story to real life.")
                        }
                    }

                    if let child = model.child {
                        SensayCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Current story settings")
                                    .font(.headline)
                                LabeledContent("Child", value: child.nickname)
                                LabeledContent("Age mode", value: child.ageBand.label)
                                LabeledContent("World", value: child.favoriteWorld.title)
                            }
                        }
                    }

                    Label("If a child may be unsafe, at risk, or experiencing severe or persistent distress, seek qualified professional help. Sensay Kids is not an emergency or diagnostic service.", systemImage: "cross.case.fill")
                        .font(.footnote)
                        .foregroundStyle(SensayTheme.secondaryInk)
                        .padding(16)
                        .background(SensayTheme.honey.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Button("Start over on this iPhone", role: .destructive) {
                        showResetConfirmation = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .padding(22)
            }
        }
        .navigationTitle("Parent corner")
        .confirmationDialog("Remove the child settings and saved stories from this iPhone?", isPresented: $showResetConfirmation) {
            Button("Remove local data", role: .destructive) { model.resetLocalData() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

private struct ParentPrinciple: View {
    let icon: String
    let title: String
    let copy: String

    init(icon: String, title: String, body: String) {
        self.icon = icon
        self.title = title
        self.copy = body
    }

    var bodyView: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(SensayTheme.coral)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(copy)
                    .font(.subheadline)
                    .foregroundStyle(SensayTheme.secondaryInk)
            }
        }
    }

    var body: some View { bodyView }
}
