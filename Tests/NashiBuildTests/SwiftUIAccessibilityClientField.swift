// SPDX-License-Identifier: Apache-2.0
// A searchable list with its toolbar button there before it, run in a session (docs/spec/SwiftUI/Sheet.md).
import SwiftUI

private struct Shelf: View {
    @Environment(\.accessibilityEnabled) private var enabled
    @State private var loaded = false
    @State private var query = ""

    var body: some View {
        NavigationStack {
            content
                .toolbar {
                    ToolbarItem { Button(action: {}, label: { Text("Add") }) }
                }
                .navigationTitle("Shelf")
        }
    }

    @ViewBuilder private var content: some View {
        if loaded {
            List { Text("Atlas") }
                .searchable(text: $query)
        } else {
            ProgressView().onAppear { loaded = true }
        }
    }
}

@main private struct AccessibilityClientFieldApp: App {
    var body: some Scene {
        WindowGroup { Shelf() }
    }
}
