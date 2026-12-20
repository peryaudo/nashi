// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_bold_weight_comparison(_ r: Recorder) {
    let font = UIFont.boldSystemFont(ofSize: 17)
    let weights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let phrase = "Population: 123,456,789" as NSString
    let width = phrase.size(withAttributes: [.font: font]).width
    let candidates = weights.map { UIFont.systemFont(ofSize: font.pointSize, weight: $0) }
    r.record("sameWidth", candidates.map { phrase.size(withAttributes: [.font: $0]).width == width })
    r.record("equal", candidates.map { $0 == font })
}
