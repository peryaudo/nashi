// SPDX-License-Identifier: Apache-2.0
// Buttons without a font at three control sizes, beside the text styles they take (docs/spec/SwiftUI/Buttons.md).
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
            Button("Mini") {}.controlSize(.mini).placed("Mini")
            Button("Small") {}.controlSize(.small).placed("Small")
            Button("Large") {}.controlSize(.large).placed("Large")
            Text("Mini").font(.subheadline).placed("MiniText")
            Text("Small").font(.subheadline).placed("SmallText")
            Text("Large").font(.body).placed("LargeText")
        }
        .buttonStyle(.borderedProminent)
    }
}

@main
private struct ControlSizePictureApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
