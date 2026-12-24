// SPDX-License-Identifier: Apache-2.0
// docs/spec/SwiftUI/ObservableEnvironment.md: the closures a view stores depend on what they read,
// and a property that the view's own state stopped it reading evaluates it once more.
import SwiftUI
import UIKit

@Observable private final class Model {
    var a = "a"
    var b = "b"
}

@MainActor private final class Journal {
    var reads: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    func read(_ key: String, _ value: String) -> String {
        reads[key, default: []].append(value)
        return value
    }
}

private struct Switching: View {
    let journal: Journal
    let model: Model
    @State private var second = false
    var body: some View {
        journal.actions["switch"] = { second = true }
        return Text(journal.read("switching", second ? model.b : model.a))
    }
}

private struct Presenting: View {
    let journal: Journal
    let model: Model
    @State private var shown = false
    var body: some View {
        journal.actions["present"] = { shown = true }
        return Color.clear.sheet(isPresented: $shown) { Text(journal.read("sheet", model.a)) }
    }
}

private struct Pushing: View {
    let journal: Journal
    let model: Model
    @State private var path: [Int] = []
    var body: some View {
        journal.actions["push"] = { path = [1] }
        return NavigationStack(path: $path) {
            Color.clear.navigationDestination(for: Int.self) { _ in Text(journal.read("destination", model.a)) }
        }
    }
}

@MainActor private func settle(_ window: UIWindow) {
    for _ in 0..<3 {
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    }
}

@MainActor private func mount<V: View>(_ view: V) -> UIWindow {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = UIHostingController(rootView: view)
    window.makeKeyAndVisible()
    settle(window)
    return window
}

@main @MainActor struct ObservedClosures {
    private static func expect(_ journal: Journal, _ key: String, _ values: [String]) {
        precondition(journal.reads[key] == values, "\(key): \(journal.reads[key] ?? [])")
    }

    static func main() {
        let journal = Journal()
        let model = Model()
        var window = mount(Switching(journal: journal, model: model))
        journal.actions["switch"]!()
        settle(window)
        model.a = "dropped"
        settle(window)
        expect(journal, "switching", ["a", "b", "b"])
        model.a = "dropped again"
        settle(window)
        expect(journal, "switching", ["a", "b", "b"])
        window.isHidden = true

        for (step, key) in [("present", "sheet"), ("push", "destination")] {
            journal.reads = [:]
            model.a = "a"
            window = step == "present" ? mount(Presenting(journal: journal, model: model))
                                       : mount(Pushing(journal: journal, model: model))
            journal.actions[step]!()
            settle(window)
            model.a = "changed"
            settle(window)
            precondition(journal.reads[key]?.first == "a" && journal.reads[key]?.last == "changed",
                         "\(key): \(journal.reads[key] ?? [])")
            window.isHidden = true
        }
    }
}
