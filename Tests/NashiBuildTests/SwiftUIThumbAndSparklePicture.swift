// SPDX-License-Identifier: Apache-2.0
// Five system symbols alone, in a label, in a button and at two font sizes
// (docs/spec/UIKit/SymbolLookup.md).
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
    let names = ["sparkle", "arrow.clockwise.circle.fill", "text.justify.left", "hand.thumbsup.fill",
                 "hand.thumbsdown.fill"]

    var body: some View {
        VStack(spacing: 30) {
            ForEach(names, id: \.self) { name in
                HStack(spacing: 24) {
                    Image(systemName: name).placed("alone.\(name)")
                    // The title is white on the white screen: what shows in the frame is the icon.
                    Label { Text("Title").foregroundStyle(.white) } icon: { Image(systemName: name) }
                        .placed("label.\(name)")
                    Button {} label: { Image(systemName: name) }.placed("button.\(name)")
                    Image(systemName: name).font(.system(size: 12)).placed("small.\(name)")
                    Image(systemName: name).font(.system(size: 40)).placed("large.\(name)")
                }
            }
        }
    }
}

@main
private struct ThumbAndSparklePictureApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
