// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit

@MainActor private enum Log {
    static var events: [String] = []
}

@Model private final class Item {
    var name: String
    init(name: String) { self.name = name }
}

@ModelActor private actor Writer {
    func store(_ names: [String]) throws {
        for name in names { modelContext.insert(Item(name: name)) }
        try modelContext.save()
    }
}

private struct ItemQuery: View {
    @Query() private var found: [Item]
    @Binding var names: [String]

    init(names: Binding<[String]>) { _names = names }

    var body: some View {
        Color.clear.onChange(of: found) { names = found.map(\.name).sorted() }
    }
}

private struct Screen: View {
    let container: ModelContainer
    @State private var names: [String] = []

    var body: some View {
        NavigationStack {
            Text("Items")
                .background { ItemQuery(names: $names) }
                .onChange(of: names.count) { Log.events.append("rows \(names.count)") }
                .onAppear {
                    Log.events.append("appeared")
                    Task {
                        do {
                            try await Writer(modelContainer: container).store(["b", "a"])
                        } catch {
                            fatalError("The write failed: \(error)")
                        }
                        Log.events.append("write returned with \(names)")
                        finish()
                    }
                }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.didActivateNotification)) { _ in
            Log.events.append("view saw activation")
        }
    }

    private func finish() {
        let expected = ["appeared", "scene active", "view saw activation", "rows 2", "write returned with [\"a\", \"b\"]"]
        guard Log.events == expected else {
            print("events: \(Log.events)")
            fflush(nil)
            exit(1)
        }
        print("launch order checked")
        exit(0)
    }
}

private final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    func sceneDidBecomeActive(_ scene: UIScene) { Log.events.append("scene active") }
}

private final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

@main private struct LaunchOrderTest: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    private let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Item.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        } catch {
            fatalError("The store could not be opened: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup { Screen(container: container).modelContainer(container) }
    }
}
