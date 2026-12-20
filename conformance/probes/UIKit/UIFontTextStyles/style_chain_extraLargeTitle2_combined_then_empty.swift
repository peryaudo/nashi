// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_style_chain_extraLargeTitle2_combined_then_empty(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .extraLargeTitle2)
    var current = original.fontDescriptor
    r.record("originalTraits", current.symbolicTraits.rawValue)
    let requests: [UIFontDescriptor.SymbolicTraits] = [[.traitBold, .traitItalic], []]
    for (index, requested) in requests.enumerated() {
        let key = String(index)
        guard let descriptor = current.withSymbolicTraits(requested) else {
            r.record(key + ".available", false)
            return
        }
        r.record(key + ".available", true)
        r.record(key + ".descriptorTraits", descriptor.symbolicTraits.rawValue)
        let font = UIFont(descriptor: descriptor, size: 0)
        r.record(key + ".resultTraits", font.fontDescriptor.symbolicTraits.rawValue)
        r.record(key + ".metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight,
                                    font.leading, font.capHeight, font.xHeight].map { Double($0) })
        current = font.fontDescriptor
    }
}
