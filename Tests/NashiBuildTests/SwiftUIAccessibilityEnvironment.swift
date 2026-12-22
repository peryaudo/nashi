// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

@MainActor private final class Readings {
    var values: [String: [Bool]] = [:]
    var push: (() -> Void)?
    var present: ((Bool) -> Void)?
}

private struct Reader: View {
    @Environment(\.accessibilityEnabled) private var enabled
    let name: String
    let readings: Readings
    var body: some View {
        readings.values[name, default: []].append(enabled)
        return Color.clear
    }
}

private struct Owner: View {
    let readings: Readings
    @State private var shown = false
    @State private var path: [Int] = []
    var body: some View {
        readings.push = { path = [1] }
        readings.present = { shown = $0 }
        return NavigationStack(path: $path) {
            Reader(name: "root", readings: readings)
                .navigationDestination(for: Int.self) { _ in Reader(name: "pushed", readings: readings) }
        }
        .sheet(isPresented: $shown) { Reader(name: "sheet", readings: readings) }
    }
}

private struct Holder: View {
    @State private var held = 0
    let readings: Readings
    var body: some View {
        _ = held
        readings.values["holder", default: []].append(false)
        return Color.clear
    }
}

private struct Installed<Content: View>: View {
    let content: Content
    @State private var shown = false
    @State private var path: [Int] = []
    let present: (@escaping () -> Void) -> Void
    var body: some View {
        present { shown = true }
        return NavigationStack(path: $path) { content.navigationDestination(for: Int.self) { _ in EmptyView() } }
            .sheet(isPresented: $shown) { EmptyView() }
    }
}

// docs/spec/SwiftUI/Sheet.md, "Evaluations at installation".
@MainActor private func evaluations(_ name: String, _ content: some View, readings: Readings) -> [Int] {
    var show: (() -> Void)?
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = UIHostingController(rootView: Installed(content: content) { show = $0 })
    window.makeKeyAndVisible()
    defer { window.isHidden = true; window.rootViewController = nil }
    func settle() -> Int {
        for _ in 0..<5 {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
        }
        return readings.values[name]?.count ?? 0
    }
    let mounted = settle()
    show?()
    return [mounted, settle()]
}

// docs/spec/SwiftUI/Sheet.md, "Accessibility probes": neither a push nor a sheet turns the value on.
@main @MainActor struct AccessibilityEnvironment {
    static func main() {
        let installed = Readings()
        let stateless = evaluations("plain", Reader(name: "plain", readings: installed), readings: installed)
        precondition(stateless == [1, 1], "a view without state: \(stateless)")
        let stateful = evaluations("holder", Holder(readings: installed), readings: installed)
        precondition(stateful == [2, 3], "a view with state: \(stateful)")
        let readings = Readings()
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Owner(readings: readings))
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        func settle() {
            for _ in 0..<5 {
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
            }
        }
        func expect(_ names: Set<String>) {
            let read = Set(readings.values.keys)
            precondition(read == names, "readers evaluated: \(read), not \(names)")
            precondition(readings.values.values.allSatisfy { !$0.contains(true) }, "\(readings.values)")
        }
        settle()
        expect(["root"])
        readings.push?()
        settle()
        expect(["root", "pushed"])
        readings.present?(true)
        settle()
        expect(["root", "pushed", "sheet"])
        let plain = UIView()
        precondition(plain.accessibilityElements == nil && plain.accessibilityElementCount() == 0)
        for index in [Int.min, -1, 0, Int.max] { precondition(plain.accessibilityElement(at: index) == nil) }
        plain.accessibilityElements = nil
        precondition(plain.accessibilityElements == nil)
        readings.present?(false)
        settle()
        expect(["root", "pushed", "sheet"])
    }
}
