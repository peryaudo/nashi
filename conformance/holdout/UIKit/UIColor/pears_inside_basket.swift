// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_pears_inside_basket(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor.black, UIColor(white: 0, alpha: 0.75)),
        (UIColor.darkGray, UIColor(white: 1.0 / 3.0, alpha: 0.75)),
        (UIColor.gray, UIColor(white: 0.5, alpha: 0.75)),
        (UIColor.lightGray, UIColor(white: 2.0 / 3.0, alpha: 0.75)),
        (UIColor.white, UIColor(white: 1, alpha: 1)),
        (UIColor.clear, UIColor(white: 0, alpha: 0))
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
