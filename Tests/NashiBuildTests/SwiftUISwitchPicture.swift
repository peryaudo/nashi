// SPDX-License-Identifier: Apache-2.0
// Switches that are tapped on and off in the picture of a session (docs/spec/SwiftUI/Tint.md).
import Foundation
import SwiftUI

private extension View {
    /// Logs where a row stands: its name and its frame in the window.
    func placed(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onAppear {
                    let frame = proxy.frame(in: .global)
                    print("frame \(name) \(frame.minX) \(frame.minY) \(frame.width) \(frame.height)")
                    fflush(nil)
                }
            }
        }
    }
}

private struct Root: View {
    @State private var plain = false
    @State private var tinted = false

    var body: some View {
        VStack(spacing: 30) {
            Toggle(isOn: $plain) { EmptyView() }.placed("Plain")
            Toggle(isOn: $tinted) { EmptyView() }.tint(Color(red: 1, green: 0, blue: 0)).placed("Tinted")
        }
        .padding(30)
    }
}

@main private struct SwitchPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
