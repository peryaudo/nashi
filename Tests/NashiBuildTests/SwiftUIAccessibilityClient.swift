// SPDX-License-Identifier: Apache-2.0
// Run in a session, which has an accessibility client (docs/spec/SwiftUI/Sheet.md).
import Glibc
import SwiftUI

private func log(_ line: String) {
    print("reading \(line)")
    fflush(nil)
}

private struct Reading: ViewModifier {
    let name: String
    var changed: () -> Void = {}
    var appeared: () -> Void = {}
    @Environment(\.accessibilityEnabled) private var enabled

    func body(content: Content) -> some View {
        content
            .onAppear {
                log("\(name) appear \(enabled)")
                appeared()
            }
            .onChange(of: enabled) { _, next in
                log("\(name) change \(next)")
                changed()
            }
    }
}

private struct Root: View {
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                Text("Root").modifier(Reading(name: "root", changed: { path = [1] }))
                Text("Written").modifier(Reading(name: "written"))
                    .environment(\.accessibilityEnabled, false)
            }
            .navigationDestination(for: Int.self) { _ in
                Text("Pushed").modifier(Reading(name: "pushed", appeared: { shown = true }))
            }
        }
        .sheet(isPresented: $shown) {
            Text("Sheet").modifier(Reading(name: "sheet", appeared: { exit(0) }))
        }
    }
}

@main private struct AccessibilityClientApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
