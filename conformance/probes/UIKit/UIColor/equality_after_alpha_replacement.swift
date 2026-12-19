// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_after_alpha_replacement(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: -0.25, green: 0.375, blue: 1.25, alpha: 0.75).withAlphaComponent(0.125),
         UIColor(red: -0.25, green: 0.375, blue: 1.25, alpha: 0.125)),
        (UIColor(white: 1.25, alpha: 0.5).withAlphaComponent(-0.25),
         UIColor(white: 1.25, alpha: 0)),
        (UIColor.orange.withAlphaComponent(1.5),
         UIColor(red: 1, green: 0.5, blue: 0, alpha: 1))
    ]
    for (index, pair) in pairs.enumerated() {
        let (first, second) = pair
        let key = String(index)
        r.record(key + ".equal", first == second)
        r.record(key + ".reverse", second.isEqual(first))
        if first == second {
            r.record(key + ".hashEqual", first.hash == second.hash)
            r.record(key + ".hashValueEqual", first.hashValue == second.hashValue)
        }
        r.record(key + ".setCount", Set([first, second]).count)
    }
}
