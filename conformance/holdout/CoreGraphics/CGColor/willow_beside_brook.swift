// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_willow_beside_brook(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.sRGB)!
    let destination = CGColor(gray: 0.5, alpha: 1).colorSpace!
    let values: [[CGFloat]] = [[0.11, 0.67, 0.43, 0.32], [0.53, 0.53, 0.53, 0.32]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value)!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".components", converted?.components?.map { Double($0) })
        r.record(key + ".alpha", converted.map { Double($0.alpha) })
    }
}
