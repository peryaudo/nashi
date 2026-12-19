// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getHue_nonfinite_combinations(_ r: Recorder) {
    func record(_ key: String, _ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) {
        let color = UIColor(red: red, green: green, blue: blue, alpha: 0.7)
        var h: CGFloat = 11
        var s: CGFloat = 12
        var b: CGFloat = 13
        var a: CGFloat = 14
        r.record(key + ".inputBits", [red, green, blue].map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".success", color.getHue(&h, saturation: &s, brightness: &b, alpha: &a))
        r.record(key + ".bits", [h, s, b, a].map { String(Double($0).bitPattern, radix: 16) })
    }

    let reds: [CGFloat] = [0.2, .nan, .infinity, -.infinity]
    let greens: [CGFloat] = [0.4, .nan, .infinity, -.infinity]
    let blues: [CGFloat] = [0.6, .nan, .infinity, -.infinity]
    for (ri, red) in reds.enumerated() {
        for (gi, green) in greens.enumerated() {
            for (bi, blue) in blues.enumerated() {
                record("combination.\(ri).\(gi).\(bi)", red, green, blue)
            }
        }
    }

    let halfMax = CGFloat.greatestFiniteMagnitude / 2
    let magnitudes: [CGFloat] = [halfMax.nextDown, halfMax, halfMax.nextUp, 1e308]
    for (index, magnitude) in magnitudes.enumerated() {
        let key = "overflow.\(index)"
        r.record(key + ".differenceFinite", (magnitude - (-magnitude)).isFinite)
        record(key + ".0", magnitude, -magnitude, 0)
        record(key + ".1", magnitude, 0, -magnitude)
        record(key + ".2", -magnitude, magnitude, 0)
        record(key + ".3", 0, magnitude, -magnitude)
        record(key + ".4", -magnitude, 0, magnitude)
        record(key + ".5", 0, -magnitude, magnitude)
    }
}
