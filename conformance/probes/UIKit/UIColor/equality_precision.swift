// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_precision(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: 0.1, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(red: 0.10000000001, green: 0.4, blue: 0.6, alpha: 0.7)),
        (UIColor(white: 0.1, alpha: 1), UIColor(white: 0.10000000001, alpha: 1))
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
