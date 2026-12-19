// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_elm_amid_sedge(_ r: Recorder) {
    let destination = CGColor(gray: 0.38, alpha: 1).colorSpace!
    let values: [[CGFloat]] = [[0.03, 0.2, 0.74], [0.25, 0.25, 0.25], [0.8, 0.09, 0.51]]
    for (index, value) in values.enumerated() {
        let original = CGColor(red: value[0], green: value[1], blue: value[2], alpha: 0.38)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".destinationEqual", converted?.colorSpace == destination)
        r.record(key + ".components", converted?.components?.map { Double($0) })
        r.record(key + ".componentBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".alpha", converted.map { Double($0.alpha) })
    }
}
