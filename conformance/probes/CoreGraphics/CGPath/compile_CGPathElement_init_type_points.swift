// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElement_init_type_points(_ r: Recorder) {
    var point = CGPoint.zero
    withUnsafeMutablePointer(to: &point) { pointer in
        let _: CGPathElement = CGPathElement(type: .moveToPoint, points: pointer)
    }
    r.record("compiled", true)
}
