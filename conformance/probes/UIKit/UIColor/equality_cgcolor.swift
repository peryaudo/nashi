// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_cgcolor(_ r: Recorder) {
    let pairs: [(UIColor, UIColor)] = [
        (UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(cgColor: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.2, 0.4, 0.6, 0.7])!)),
        (UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(cgColor: CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.2, 0.4, 0.6, 0.7])!)),
        (UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(cgColor: CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: [0.2, 0.4, 0.6, 0.7])!)),
        (UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7), UIColor(cgColor: UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7).cgColor))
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
