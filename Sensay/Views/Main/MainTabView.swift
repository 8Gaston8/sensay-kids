import SwiftUI

struct MainTabView: View {
    let model: AppModel

    var body: some View {
        TabView {
            NavigationStack {
                CreateStoryView(model: model)
            }
            .tabItem { Label("Guidance", systemImage: "heart.text.square.fill") }

            NavigationStack {
                StoryLibraryView(model: model)
            }
            .tabItem { Label("Our stories", systemImage: "books.vertical.fill") }

            NavigationStack {
                ParentCornerView(model: model)
            }
            .tabItem { Label("Parent", systemImage: "heart.text.square.fill") }

            NavigationStack {
                FeedbackView()
            }
            .tabItem { Label("Feedback", systemImage: "bubble.left.and.bubble.right.fill") }
        }
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarBackground(Color.white.opacity(0.96), for: .tabBar)
    }
}
