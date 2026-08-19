import SwiftUI

@main
struct SensayApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .tint(SensayTheme.coral)
        }
    }
}
