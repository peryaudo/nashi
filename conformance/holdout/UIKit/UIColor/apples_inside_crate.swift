// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_apples_inside_crate(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor.black, UIColor(red: 0, green: 0, blue: 0, alpha: 1)),
        (UIColor.darkGray, UIColor(red: 1.0 / 3.0, green: 1.0 / 3.0, blue: 1.0 / 3.0, alpha: 1)),
        (UIColor.gray, UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1)),
        (UIColor.lightGray, UIColor(red: 2.0 / 3.0, green: 2.0 / 3.0, blue: 2.0 / 3.0, alpha: 1)),
        (UIColor.white, UIColor(red: 1, green: 1, blue: 1, alpha: 1)),
        (UIColor.clear, UIColor(red: 0, green: 0, blue: 0, alpha: 0)),
        (UIColor.red, UIColor(red: 1, green: 0, blue: 0, alpha: 0.75)),
        (UIColor.green, UIColor(red: 0, green: 1, blue: 0, alpha: 0.75)),
        (UIColor.blue, UIColor(red: 0, green: 0, blue: 1, alpha: 0.75)),
        (UIColor.cyan, UIColor(red: 0, green: 1, blue: 1, alpha: 1)),
        (UIColor.magenta, UIColor(red: 1, green: 0, blue: 1, alpha: 1)),
        (UIColor.yellow, UIColor(red: 1, green: 1, blue: 0, alpha: 1)),
        (UIColor.brown, UIColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 0.75)),
        (UIColor.orange, UIColor(red: 1, green: 0.5, blue: 0, alpha: 1)),
        (UIColor.purple, UIColor(red: 0.5, green: 0, blue: 0.5, alpha: 1))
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
