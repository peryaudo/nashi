// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addArc_center_radius_startAngle_endAngle_clockwise(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint, CGFloat, CGFloat, CGFloat, Bool) -> Void = CGContext.addArc(center:radius:startAngle:endAngle:clockwise:)
    r.record("compiles", true)
}
