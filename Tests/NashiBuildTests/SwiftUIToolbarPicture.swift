// SPDX-License-Identifier: Apache-2.0
// The parts of toolbars in the picture of a session, and what a tap on them reaches
// (docs/spec/SwiftUI/Toolbars.md).
import Foundation
import SwiftUI

// Unbuffered, so that the test reads it while the app runs.
private func report(_ name: String) {
    let line = Array("ran \(name)\n".utf8)
    _ = write(STDERR_FILENO, line, line.count)
}

private struct Root: View {
    @State private var plain = false

    var body: some View {
        NavigationStack {
            Color.white
            .navigationTitle("Heading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(action: { report("cancel") }) { Text("Cancel") } }
                ToolbarItem(placement: .principal) { Button(action: { report("middle") }) { Text("Middle") } }
                ToolbarItem(placement: .confirmationAction) { Button(action: { report("done") }) { Text("Done") } }
                ToolbarItem(placement: .secondaryAction) { Button(action: { report("unseen") }) { Text("Unseen") } }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button(action: { report("left") }) { Text("Left") }
                    Spacer()
                    Button(action: { report("off") }) { Text("Off") }.disabled(true)
                    Spacer()
                    Button(action: { report("switch"); plain.toggle() }) { Text("Switch") }
                }
            }
            .toolbar(plain ? .hidden : .visible, for: .navigationBar)
        }
    }
}

private struct Banner: View {
    var body: some View {
        NavigationStack {
            Color.white
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button(action: {}) { Text("Item") } }
                .toolbarBackground(Color(.sRGB, red: 0, green: 0.25, blue: 0.75), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

@main private struct ToolbarPictureApp: App {
    var body: some Scene {
        WindowGroup {
            if ProcessInfo.processInfo.environment["NASHI_TOOLBAR_BANNER"] != nil { Banner() } else { Root() }
        }
    }
}
