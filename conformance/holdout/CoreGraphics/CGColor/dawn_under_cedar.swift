// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_dawn_under_cedar(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let values: [CGFloat] = [0.002, 0.015, 0.025, 0.032]
    for (index, value) in values.enumerated() {
        let original = CGColor(gray: value, alpha: 0.43)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".components", converted?.components?.map { Double($0) })
        r.record(key + ".alpha", converted.map { Double($0.alpha) })
    }
}
