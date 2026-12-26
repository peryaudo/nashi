// SPDX-License-Identifier: Apache-2.0
// The short final word of a paragraph in a text of two sizes (docs/spec/SwiftUI/TextLineBreaks.md).
import SwiftUI
import UIKit

@main private struct ShortEndParts {
    @MainActor static func main() {
        func size(_ text: Text) -> CGSize {
            UIHostingController(rootView: text).sizeThatFits(in: CGSize(width: 240, height: CGFloat.greatestFiniteMagnitude))
        }
        // Taking "WW" down to "WWWWWW" would widen the widest line, so the breaks stay.
        let large = Text(verbatim: "iiiiiiiiiiiiiiii WW WWWWWW").font(.system(size: 30))
        let small = Text(verbatim: "aaaaaaaaaaaaaaaaaaaaaaaaa").font(.system(size: 10))
        let both = Text(verbatim: "aaaaaaaaaaaaaaaaaaaaaaaaa\n").font(.system(size: 10)) + large
        for measured in [size(small), size(large), size(both)] {
            print(Double(measured.width), Double(measured.height))
        }
    }
}
