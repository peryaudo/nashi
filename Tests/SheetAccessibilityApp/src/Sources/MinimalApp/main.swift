// SPDX-License-Identifier: Apache-2.0
// Logs EnvironmentValues.accessibilityEnabled at a root view, in a pushed view and in a sheet,
// first below a root that writes false, then below one that writes nothing, and last below one
// that writes false from @State.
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

// Writes into its content what it holds in @State: what onAppear copied there, or `first`.
private struct Overrides: ViewModifier {
    let name: String
    var first: Bool?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.sizeCategory) private var sizeCategory
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityEnabled) private var enabled
    @State private var values = EnvironmentValues()

    func body(content: Content) -> some View {
        content
            .onAppear {
                values.colorScheme = colorScheme
                values.sizeCategory = sizeCategory
                values.layoutDirection = layoutDirection
                values.locale = .current
                values.accessibilityEnabled = first ?? enabled
                log("\(name) copy \(values.accessibilityEnabled)")
            }
            .environment(\.locale, values.locale)
            .environment(\.sizeCategory, values.sizeCategory)
            .environment(\.layoutDirection, values.layoutDirection)
            .environment(\.accessibilityEnabled, values.accessibilityEnabled)
            .overlay(Toggle(isOn: $values.accessibilityEnabled) { Text("Copied") }.padding(), alignment: .bottom)
            .environment(\.colorScheme, values.colorScheme)
    }
}

private struct OverriddenPushed: View {
    @State private var shown = false

    var body: some View {
        Choice(title: "Present") { shown = true }
            .modifier(Reading(name: "override pushed"))
            .sheet(isPresented: $shown) {
                NavigationStack {
                    Choice(title: "Dismiss") { shown = false }
                        .modifier(Reading(name: "override sheet"))
                        .navigationTitle("Sheet")
                }
                .modifier(Overrides(name: "override sheet"))
            }
    }
}

private struct OverriddenRoot: View {
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Choice(title: "Open") { path = [1] }
                Presenting(title: "Root sheet", name: "from override root")
            }
                .modifier(Reading(name: "override root"))
                .navigationTitle("Home")
                .navigationDestination(for: Int.self) { _ in OverriddenPushed() }
        }
    }
}

private struct Root: View {
    let leave: () -> Void
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Choice(title: "Show sheet") { shown = true }
                Choice(title: "Push") { path = [1] }
                Choice(title: "Overrides", action: leave)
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

private struct CopyingSheet: View {
    let close: () -> Void
    @Environment(\.accessibilityEnabled) private var enabled
    @State private var copy: Bool?

    var body: some View {
        VStack(spacing: 0) {
            Choice(title: "Close") {
                log("written sheet copy at close \(String(describing: copy))")
                close()
            }
            Toggle(isOn: .constant(copy == true)) { Text("Copied") }.padding()
        }
        .onAppear { copy = enabled }
        .onChange(of: copy) { _, next in log("written sheet copy \(String(describing: next))") }
    }
}

// Copies the value into @State in an onAppear around whatever it modifies.
private struct Copying: ViewModifier {
    let name: String
    @Environment(\.accessibilityEnabled) private var enabled
    @State private var copy: Bool?

    func body(content: Content) -> some View {
        content
            .onAppear { copy = enabled }
            .onChange(of: copy) { _, next in log("\(name) copy \(String(describing: next))") }
    }
}

private struct Presenting: View {
    let title: String
    let name: String
    @State private var shown = false

    var body: some View {
        Choice(title: title) { shown = true }
            .sheet(isPresented: $shown) {
                Choice(title: "Dismiss") { shown = false }
                    .modifier(Reading(name: name))
                    .modifier(Copying(name: name))
            }
    }
}

private struct StackSheet: View {
    let close: () -> Void

    var body: some View {
        NavigationStack {
            Choice(title: "Dismiss", action: close)
                .modifier(Reading(name: "in stack"))
                .navigationTitle("Stack")
        }
        .modifier(Reading(name: "around stack"))
        .modifier(Copying(name: "around stack"))
    }
}

private struct WrittenRoot: View {
    let leave: () -> Void
    @State private var shown = false
    @State private var stack = false
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Choice(title: "Show sheet") { stack = false; shown = true }
                Choice(title: "Push") { path = [1] }
                Choice(title: "Plain", action: leave)
                Choice(title: "Show stack") { stack = true; shown = true }
                Presenting(title: "Screen sheet", name: "from screen")
            }
            .modifier(Reading(name: "written root"))
            .navigationTitle("Home")
            .navigationDestination(for: Int.self) { _ in
                Presenting(title: "Pushed sheet", name: "from pushed")
                    .modifier(Reading(name: "written pushed"))
            }
        }
        .sheet(isPresented: $shown) {
            if stack {
                StackSheet { shown = false }
            } else {
                CopyingSheet { shown = false }.modifier(Reading(name: "written sheet"))
            }
        }
    }
}

private struct Window: View {
    @State private var plain = false
    @State private var overridden = false

    var body: some View {
        if overridden {
            OverriddenRoot().modifier(Overrides(name: "override root", first: false))
        } else if plain {
            Root { overridden = true }
        } else {
            WrittenRoot { plain = true }
                .environment(\.accessibilityEnabled, false)
                .modifier(Reading(name: "outside"))
        }
    }
}

private struct SheetAccessibilityApp: App {
    var body: some Scene {
        WindowGroup { Window() }
    }
}

SheetAccessibilityApp.main()
