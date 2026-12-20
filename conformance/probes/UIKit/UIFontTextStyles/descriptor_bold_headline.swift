// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_descriptor_bold_headline(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .headline)
    r.record("originalBold", original.fontDescriptor.symbolicTraits.contains(.traitBold))
    guard let descriptor = original.fontDescriptor.withSymbolicTraits(.traitBold) else {
        r.record("available", false)
        return
    }
    r.record("available", true)
    for size: CGFloat in [0, 20] {
        let font = UIFont(descriptor: descriptor, size: size)
        let key = String(Double(size))
        r.record(key + ".metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
        r.record(key + ".bold", font.fontDescriptor.symbolicTraits.contains(.traitBold))
        let phrase = "Population: 123,456,789" as NSString
        let width = phrase.size(withAttributes: [.font: font]).width
        let weights: [UIFont.Weight] = [.semibold, .bold]
        r.record(key + ".sameWidth", weights.map { phrase.size(withAttributes: [.font: UIFont.systemFont(ofSize: font.pointSize, weight: $0)]).width == width })
    }
}
