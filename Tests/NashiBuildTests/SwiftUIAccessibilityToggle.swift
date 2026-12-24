// SPDX-License-Identifier: Apache-2.0
// A switch that is disabled until the button is tapped (docs/spec/SwiftUI/AccessibilityModifiers.md).
import SwiftUI

private struct Root: View {
    @State private var locked = true

    var body: some View {
        VStack(spacing: 20) {
            Button(action: { locked = false }) { Text("Unlock") }
            Toggle(isOn: .constant(true)) { Text("Switch") }.frame(width: 260).disabled(locked)
        }
    }
}

@main private struct ToggleApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
