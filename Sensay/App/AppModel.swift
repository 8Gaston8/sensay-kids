import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    var child: ChildProfile?
    var stories: [Story] = []

    private let storage: UserDefaults

    init(storage: UserDefaults = .standard) {
        self.storage = storage
        restore()
    }

    func saveChild(_ profile: ChildProfile) {
        child = profile
        save()
    }

    func addStory(_ story: Story) {
        stories.insert(story, at: 0)
        save()
    }

    func resetLocalData() {
        child = nil
        stories = []
        save()
    }

    private func restore() {
        let decoder = JSONDecoder()
        if let data = storage.data(forKey: Keys.child) {
            child = try? decoder.decode(ChildProfile.self, from: data)
        }
        if let data = storage.data(forKey: Keys.stories) {
            stories = (try? decoder.decode([Story].self, from: data)) ?? []
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        storage.set(try? encoder.encode(child), forKey: Keys.child)
        storage.set(try? encoder.encode(stories), forKey: Keys.stories)
    }

    private enum Keys {
        static let child = "sensay.child"
        static let stories = "sensay.stories"
    }
}
