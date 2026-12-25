// SPDX-License-Identifier: Apache-2.0
// @AppStorage in a session: what it draws and what it stores (docs/spec/SwiftUI/AppStorage.md).
import Foundation
import SwiftUI

private enum Mode: String { case off, low, high }
private enum Level: Int { case one = 1, two, three }

private let suite = "nashi.tests.appstorage"

private let group = "nashi.tests.appstorage.group"

private func describe(_ store: UserDefaults, _ keys: [String]) -> String {
    keys.map { store.object(forKey: $0).map { "\($0)" } ?? "absent" }.joined(separator: " ")
}

// Writes while its body is evaluated.
private struct Early: View {
    let store: UserDefaults
    @AppStorage("early") private var early = 0

    var body: some View {
        let first = early
        if first == 0 { early = 5 }
        return Text("early \(early) \(describe(store, ["early"]))")
    }
}

// A new store object for every view value, as an app group's is usually written.
private struct Row: View {
    let name: String
    @AppStorage private var shared: Int

    init(_ name: String) {
        self.name = name
        _shared = AppStorage(wrappedValue: 3, "shared", store: UserDefaults(suiteName: group))
    }

    var body: some View {
        let _ = NSLog("ROW evaluated")
        return Button(action: { shared += 1 }) { Text("\(name) \(shared)") }
    }
}

// Its store comes from the environment, built anew by the closure that builds the row.
private struct Scoped: View {
    @AppStorage("scoped") private var scoped = 8

    var body: some View {
        Button(action: { scoped += 1 }) { Text("scoped \(scoped)") }
    }
}

// A dotted key, which hears only what a store object that a property was given posts.
private struct Dotted: View {
    let store: UserDefaults
    @AppStorage("dotted.count") private var dotted = 4

    var body: some View {
        Text("dotted \(dotted) \(describe(store, ["dotted.count"]))")
    }
}

private struct Root: View {
    let store: UserDefaults
    let sceneCount: Int
    let bump: () -> Void
    @AppStorage("flag") private var flag = false
    @AppStorage("count") private var count = 7
    @AppStorage("ratio") private var ratio = 2.5
    @AppStorage("mode") private var mode = Mode.low
    @AppStorage("maybe") private var maybe: Int?
    @AppStorage("text") private var fromString = 99
    @AppStorage("fraction") private var fromDouble = 99
    @AppStorage("unknown") private var unknown = Mode.low
    @AppStorage("registered") private var registered = 7
    @AppStorage("level") private var level = Level.two
    @AppStorage("yes") private var yes = false
    @AppStorage("half") private var half = -1.0
    @AppStorage("when") private var when = Date(timeIntervalSinceReferenceDate: 1)
    @AppStorage("blob") private var blob = Data([0])
    @AppStorage("link") private var link: URL?

    private var forms: String {
        let date = store.object(forKey: "when") as? Date
        let data = store.object(forKey: "blob") as? Data
        let path = store.object(forKey: "link") as? String
        return "\(date.map { "\($0.timeIntervalSinceReferenceDate)" } ?? "absent") "
            + "\(data.map { "\(Array($0))" } ?? "absent") \(path ?? "absent")"
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("values \(String(flag)) \(count) \(String(ratio)) \(mode.rawValue) \(maybe.map(String.init) ?? "nil")")
                // A session lists a screen's elements where the screen writes some accessibility.
                .accessibilityAddTraits(.isHeader)
            Text("converted \(fromString) \(fromDouble) \(unknown.rawValue) \(registered)")
            Text("stored \(describe(store, ["flag", "count", "ratio", "mode", "maybe", "registered"]))")
            Text("others \(level.rawValue) \(String(yes)) \(String(half))")
            Text("read \(String(when.timeIntervalSinceReferenceDate)) \(String(blob.count)) \(link?.path ?? "nil")")
            Text("forms \(forms)")
            Early(store: store)
            Button(action: bump) { Text("scene \(sceneCount)") }
            ForEach(["row"], id: \.self) { Row($0) }
            ForEach(["scoped"], id: \.self) { _ in
                Scoped().defaultAppStorage(UserDefaults(suiteName: group)!)
            }
            Button(action: {
                flag = true
                count = 41
                ratio = 2.75
                mode = .high
                maybe = 1
                when = Date(timeIntervalSinceReferenceDate: 9)
                blob = Data([8, 7])
                link = URL(fileURLWithPath: "/n/x")
            }) { Text("Write") }
            Button(action: { store.set(50, forKey: "count") }) { Text("Outside") }
            Button(action: {
                let twin = UserDefaults(suiteName: suite)!
                twin.set(61, forKey: "dotted.count")
                twin.set(60, forKey: "count")
            }) { Text("Twin") }
            Button(action: { maybe = nil }) { Text("Erase") }
            Dotted(store: store)
        }
    }
}

// A scene whose own store is built anew every time the app's body is evaluated.
private struct Main: Scene {
    let store: UserDefaults
    @AppStorage("scene", store: UserDefaults(suiteName: group)) private var count = 1

    var body: some Scene {
        WindowGroup { Root(store: store, sceneCount: count, bump: { count += 1 }) }
    }
}

@main private struct AppStoragePictureApp: App {
    private let store: UserDefaults

    init() {
        store = UserDefaults(suiteName: suite)!
        store.removePersistentDomain(forName: suite)
        store.removePersistentDomain(forName: group)
        store.set("5", forKey: "text")
        store.set(2.67, forKey: "fraction")
        store.set("zz", forKey: "unknown")
        store.set("3", forKey: "level")
        store.set("YES", forKey: "yes")
        store.set("1.5", forKey: "half")
        store.register(defaults: ["registered": 31])
    }

    var body: some Scene {
        Main(store: store)
            .defaultAppStorage(store)
    }
}
