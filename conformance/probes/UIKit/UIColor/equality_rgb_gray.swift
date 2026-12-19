// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_rgb_gray(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: 1, green: 1, blue: 1, alpha: 1), UIColor(white: 1, alpha: 1)),
        (UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.7), UIColor(white: 0.5, alpha: 0.7))
    ]
    for (index, pair) in pairs.enumerated() {
        let (first, second) = pair
        let key = String(index)
        r.record(key + ".equal", first == second)
        r.record(key + ".isEqual", first.isEqual(second))
        r.record(key + ".reverse", second.isEqual(first))
        if first == second {
            r.record(key + ".hashEqual", first.hash == second.hash)
            r.record(key + ".hashValueEqual", first.hashValue == second.hashValue)
        }
        r.record(key + ".setCount", Set([first, second]).count)
    }
}
