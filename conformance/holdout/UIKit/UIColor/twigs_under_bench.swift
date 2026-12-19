// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_twigs_under_bench(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 0.4), UIColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 0.4)),
        (UIColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 0.4), UIColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 0.5))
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
