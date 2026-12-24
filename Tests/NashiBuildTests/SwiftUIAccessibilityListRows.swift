// SPDX-License-Identifier: Apache-2.0
// Writes around rows a List takes one by one (docs/spec/SwiftUI/AccessibilityModifiers.md).
import SwiftUI

private let names = ["first", "second"]

private struct Root: View {
    private var which: String { CommandLine.arguments.last ?? "" }

    var body: some View {
        switch which {
        case "identified":
            List {
                ForEach(names, id: \.self) { Text($0) }.accessibilityIdentifier("rows")
                Text("third").accessibilityLabel("inside")
            }
        case "section":
            List { Section { Text("first") }.accessibilityHidden(true) }
        case "each":
            List { ForEach(names, id: \.self) { Text($0) }.accessibilityLabel("all") }
        case "group":
            List {
                Group {
                    Text("first")
                    Text("second")
                }
                .accessibilityValue("both")
            }
        default:
            Text("no such case")
        }
    }
}

@main private struct ListRowsApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
