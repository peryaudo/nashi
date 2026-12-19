// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addArc_tangent1End_tangent2End_radius(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint, CGPoint, CGFloat) -> Void = CGContext.addArc(tangent1End:tangent2End:radius:)
    r.record("compiles", true)
}
