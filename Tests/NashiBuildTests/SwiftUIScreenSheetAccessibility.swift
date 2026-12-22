// SPDX-License-Identifier: Apache-2.0
// Sheets presented from inside navigation screens, in a session (docs/spec/SwiftUI/Sheet.md).
import Glibc
import SwiftUI

private func log(_ line: String) {
    print("reading \(line)")
    fflush(nil)
}

private struct Reading: ViewModifier {
    let name: String
    var appeared: () -> Void = {}
    var changed: (Bool) -> Void = { _ in }
    @Environment(\.accessibilityEnabled) private var enabled

    func body(content: Content) -> some View {
        content
            .onAppear {
                log("\(name) appear \(enabled)")
                appeared()
            }
            .onChange(of: enabled) { _, next in
                log("\(name) change \(next)")
                changed(next)
            }
    }
}

// Late enough for the readings of the current update to be logged first.
@MainActor private func later(_ action: @escaping @MainActor () -> Void) {
    Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in MainActor.assumeIsolated(action) }
}

private struct Pushed: View {
    @State private var shown = false

    var body: some View {
        Text("Pushed")
            .modifier(Reading(name: "pushed", changed: { if $0 && !shown { later { shown = true } } }))
            .sheet(isPresented: $shown) {
                Text("Sheet")
                    .modifier(Reading(name: "inner"))
                    .environment(\.accessibilityEnabled, false)
                    .modifier(Reading(name: "from-pushed", appeared: { later { exit(0) } }))
            }
    }
}

private struct Root: View {
    @State private var shown = false
    @State private var path: [Int] = []
    @State private var started = false

    var body: some View {
        NavigationStack(path: $path) {
            Text("Root")
                .modifier(Reading(name: "root", changed: { enabled in
                    if enabled && !started {
                        started = true
                        later { shown = true }
                    }
                }))
                .sheet(isPresented: $shown) {
                    Text("Sheet").modifier(Reading(name: "from-root", appeared: {
                        later {
                            shown = false
                            later { path = [1] }
                        }
                    }))
                }
                .navigationDestination(for: Int.self) { _ in Pushed() }
        }
    }
}

@main private struct ScreenSheetAccessibilityApp: App {
    var body: some Scene {
        WindowGroup { Root().environment(\.accessibilityEnabled, false) }
    }
}
