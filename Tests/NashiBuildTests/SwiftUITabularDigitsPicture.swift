// SPDX-License-Identifier: Apache-2.0
// Digits of one width in the picture of a session (docs/spec/UIKit/UIFontTextStyles.md T11b).
import Foundation
import SwiftUI

private extension View {
    /// Logs where a text stands: its name and its frame in the window.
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
        VStack(alignment: .leading, spacing: 20) {
            Text(verbatim: "0").monospacedDigit().font(.system(size: 200)).placed("Zero")
            Text("order number 0042").monospacedDigit().placed("Text")
            Text("order number 0042").font(.system(size: 30).monospacedDigit()).placed("Font")
            Text("order number 0042").placed("Plain")
        }
        .font(.system(size: 30))
        .padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
    }
}

@main private struct TabularDigitsPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
