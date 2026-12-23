// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_factory_one_width(_ r: Recorder) {
    for (key, weight) in [("regular", UIFont.Weight.regular), ("bold", UIFont.Weight.bold)] {
        let font = UIFont.monospacedSystemFont(ofSize: 17, weight: weight)
        func width(_ character: Character) -> CGFloat {
            (String(repeating: character, count: 8) as NSString).size(withAttributes: [.font: font]).width
        }
        let reference = width("0")
        r.record(key + ".digits", "0123456789".allSatisfy { abs(width($0) - reference) < 0.001 })
        let others: [(String, Character)] = [("i", "i"), ("M", "M"), ("W", "W"), ("period", "."), ("space", " ")]
        for (name, character) in others {
            r.record(key + "." + name, abs(width(character) - reference) < 0.001)
        }
    }
}
