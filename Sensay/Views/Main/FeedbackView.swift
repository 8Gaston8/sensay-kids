import Foundation
import SwiftUI

struct FeedbackView: View {
    @State private var topic: FeedbackTopic = .idea
    @State private var message = ""
    @State private var submissionState: SubmissionState = .idle

    var body: some View {
        ZStack {
            SensayBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Help us improve")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(SensayTheme.ink)
                        Text("Your experience can shape what Sensay Kids becomes next.")
                            .foregroundStyle(SensayTheme.secondaryInk)
                            .lineSpacing(3)
                    }

                    SensayCard {
                        VStack(alignment: .leading, spacing: 18) {
                            Label("What would you like to tell us?", systemImage: "book.pages.fill")
                                .font(.headline)
                                .foregroundStyle(SensayTheme.coral)

                            Picker("Feedback topic", selection: $topic) {
                                ForEach(FeedbackTopic.allCases) { topic in
                                    Text(topic.title).tag(topic)
                                }
                            }
                            .pickerStyle(.menu)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Write your feedback")
                                    .font(.subheadline.weight(.semibold))
                                TextEditor(text: $message)
                                    .frame(minHeight: 180)
                                    .padding(10)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(SensayTheme.ink.opacity(0.12), lineWidth: 1)
                                    }
                                    .onChange(of: message) { _, newValue in
                                        if newValue.count > 2_000 { message = String(newValue.prefix(2_000)) }
                                        submissionState = .idle
                                    }

                                Text("Please do not include your child’s full name or private details.")
                                    .font(.caption)
                                    .foregroundStyle(SensayTheme.secondaryInk)
                            }

                            Button {
                                Task { await submit() }
                            } label: {
                                HStack {
                                    Spacer()
                                    if submissionState == .sending {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Send feedback")
                                        Image(systemName: "paperplane.fill")
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 || submissionState == .sending)

                            statusMessage
                        }
                    }
                }
                .padding(22)
            }
        }
        .navigationTitle("Feedback")
    }

    @ViewBuilder
    private var statusMessage: some View {
        switch submissionState {
        case .idle, .sending:
            EmptyView()
        case .sent:
            Label("Thank you. Your note is safely in our hands.", systemImage: "checkmark.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(SensayTheme.sage)
        case .failed:
            Label("We could not send that just now. Please keep your note and try again.", systemImage: "exclamationmark.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(SensayTheme.coral)
        }
    }

    @MainActor
    private func submit() async {
        let cleanMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanMessage.count >= 10,
              let url = URL(string: "https://sensay-story-tester.davidcodex3.chatgpt.site/api/feedback") else { return }

        submissionState = .sending
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(FeedbackRequest(topic: topic.rawValue, message: cleanMessage, source: "ios"))
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
                throw FeedbackError.rejected
            }
            message = ""
            submissionState = .sent
        } catch {
            submissionState = .failed
        }
    }
}

private enum FeedbackTopic: String, CaseIterable, Identifiable {
    case whatWorked = "what-worked"
    case unclear
    case idea
    case problem

    var id: String { rawValue }

    var title: String {
        switch self {
        case .whatWorked: "Something I liked"
        case .unclear: "Something felt unclear"
        case .idea: "I have an idea"
        case .problem: "Something did not work"
        }
    }
}

private enum SubmissionState {
    case idle
    case sending
    case sent
    case failed
}

private struct FeedbackRequest: Encodable {
    let topic: String
    let message: String
    let source: String
}

private enum FeedbackError: Error {
    case rejected
}
