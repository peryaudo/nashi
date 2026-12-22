// SPDX-License-Identifier: Apache-2.0
// Logs EnvironmentValues.accessibilityEnabled at a root view, in a pushed view and in a sheet.
import Foundation
import SwiftUI
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

private func log(_ line: String) {
    print("NASHI_LAUNCH: " + line)
    fflush(nil)
}

private struct Reading: ViewModifier {
    let name: String
    @Environment(\.accessibilityEnabled) private var enabled

    func body(content: Content) -> some View {
        content
            .onAppear { log("\(name) appear \(enabled)") }
            .onChange(of: enabled) { _, next in log("\(name) change \(next)") }
    }
}

private struct Choice: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct Root: View {
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Choice(title: "Show sheet") { shown = true }
                Choice(title: "Push") { path = [1] }
            }
            .modifier(Reading(name: "root"))
            .navigationTitle("Home")
            .navigationDestination(for: Int.self) { _ in
                Text("Pushed").modifier(Reading(name: "pushed"))
            }
        }
        .sheet(isPresented: $shown) {
            Choice(title: "Close") { shown = false }.modifier(Reading(name: "sheet"))
        }
    }
}

private struct SheetAccessibilityApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}

SheetAccessibilityApp.main()
