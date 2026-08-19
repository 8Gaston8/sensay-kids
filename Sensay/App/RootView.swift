import SwiftUI

struct RootView: View {
    let model: AppModel

    var body: some View {
        Group {
            if model.child == nil {
                QuickStartView(model: model)
            } else {
                MainTabView(model: model)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: model.child?.id)
    }
}
