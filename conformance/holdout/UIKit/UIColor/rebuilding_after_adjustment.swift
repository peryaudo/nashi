// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_rebuilding_after_adjustment(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: 1.125, green: -0.125, blue: 0.625, alpha: 0.25).withAlphaComponent(0.875),
         UIColor(red: 1.125, green: -0.125, blue: 0.625, alpha: 0.875)),
        (UIColor(white: -0.375, alpha: 0.25).withAlphaComponent(1.75),
         UIColor(white: -0.375, alpha: 1)),
        (UIColor.green.withAlphaComponent(-0.75),
         UIColor(red: 0, green: 1, blue: 0, alpha: 0))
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
