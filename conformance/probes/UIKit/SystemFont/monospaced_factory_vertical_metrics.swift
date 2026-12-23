// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_factory_vertical_metrics(_ r: Recorder) {
    for size in [12, 17, 34] {
        for (name, weight) in [("regular", UIFont.Weight.regular), ("bold", UIFont.Weight.bold)] {
            let font = UIFont.monospacedSystemFont(ofSize: CGFloat(size), weight: weight)
            let key = "\(name)\(size)"
            r.record(key + ".ascender", Double(font.ascender))
            r.record(key + ".descender", Double(font.descender))
            r.record(key + ".capHeight", Double(font.capHeight))
            r.record(key + ".xHeight", Double(font.xHeight))
            r.record(key + ".leading", Double(font.leading))
            r.record(key + ".lineHeight", Double(font.lineHeight))
        }
    }
    let others: [(String, UIFont.Weight)] = [
        ("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("medium", .medium),
        ("semibold", .semibold), ("heavy", .heavy), ("black", .black)
    ]
    for (name, weight) in others {
        let font = UIFont.monospacedSystemFont(ofSize: 17, weight: weight)
        r.record("\(name)17.xHeight", Double(font.xHeight))
    }
    let regular = UIFont.monospacedSystemFont(ofSize: 17, weight: .regular)
    let converted = regular.fontDescriptor.withSymbolicTraits(.traitBold)
    r.record("converted17.xHeight", converted.map { Double(UIFont(descriptor: $0, size: 17).xHeight) })
}
