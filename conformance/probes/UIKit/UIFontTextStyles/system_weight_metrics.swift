// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_weight_metrics(_ r: Recorder) {
    let weights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    for (index, weight) in weights.enumerated() {
        let font = UIFont.systemFont(ofSize: 17, weight: weight)
        r.record(String(index), [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
    }
}
