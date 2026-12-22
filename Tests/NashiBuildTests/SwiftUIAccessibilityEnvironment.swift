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

// docs/spec/SwiftUI/Sheet.md, "Accessibility probes": neither a push nor a sheet turns the value on.
@main @MainActor struct AccessibilityEnvironment {
    static func main() {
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
        readings.present?(false)
        settle()
        expect(["root", "pushed", "sheet"])
    }
}
