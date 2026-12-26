// SPDX-License-Identifier: Apache-2.0
// Spinners at every control size, beside a text and inside a large group (docs/spec/SwiftUI/FormControls.md).
import Foundation
import SwiftUI

private extension View {
    /// Logs where a view stands: its name and its frame in the window.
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
    var body: some View {
        VStack(spacing: 20) {
            ProgressView().controlSize(.mini).placed("mini")
            ProgressView().controlSize(.small).placed("small")
            ProgressView().placed("regular")
            ProgressView().controlSize(.large).placed("large")
            ProgressView().controlSize(.extraLarge).placed("extraLarge")
            HStack {
                ProgressView().controlSize(.small).placed("beside")
                Text("Loading").placed("text")
            }
            VStack(spacing: 10) {
                ProgressView().placed("grouped")
                Text("Loading")
            }
            .controlSize(.large)
        }
    }
}

@main
private struct SpinnerPictureApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
