// SPDX-License-Identifier: Apache-2.0
// Run in a session, which has an accessibility client (docs/spec/SwiftUI/Sheet.md).
import Glibc
import SwiftUI

private func log(_ line: String) {
    print("reading \(line)")
    fflush(nil)
}

// Each step follows from a reading, so none of them races the client's arrival.
private struct Reading: ViewModifier {
    let name: String
    var appeared: (Bool) -> Void = { _ in }
    var changed: (Bool) -> Void = { _ in }
    @Environment(\.accessibilityEnabled) private var enabled

    func body(content: Content) -> some View {
        content
            .onAppear {
                log("\(name) appear \(enabled)")
                appeared(enabled)
            }
            .onChange(of: enabled) { _, next in
                log("\(name) change \(next)")
                changed(next)
            }
    }
}

// The next turn of the run loop but one: the readings of the current update are logged by then.
@MainActor private func later(_ action: @escaping @MainActor () -> Void) {
    Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in MainActor.assumeIsolated(action) }
}

private struct Copying: View {
    @Environment(\.accessibilityEnabled) private var enabled
    @State private var copy: Bool?

    var body: some View {
        NavigationStack {
            Text("Sheet").modifier(Reading(name: "stacked"))
        }
            .onAppear { copy = enabled }
            .onChange(of: copy) { _, next in log("copy \(String(describing: next))") }
    }
}

private struct Root: View {
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            Text("Root")
                .modifier(Reading(name: "root", appeared: { enabled in
                    if enabled { later { shown = true } }
                }, changed: { enabled in
                    if enabled && !shown && path.isEmpty { later { if !shown { path = [1] } } }
                }))
                .navigationDestination(for: Int.self) { _ in
                    Text("Pushed").modifier(Reading(name: "pushed", changed: { _ in later { path = [] } }))
                }
        }
        .sheet(isPresented: $shown) {
            Copying().modifier(Reading(name: "sheet", changed: { _ in
                later {
                    shown = false
                    later { exit(0) }
                }
            }))
        }
    }
}

@main private struct WrittenAccessibilityApp: App {
    var body: some Scene {
        WindowGroup { Root().environment(\.accessibilityEnabled, false) }
    }
}
